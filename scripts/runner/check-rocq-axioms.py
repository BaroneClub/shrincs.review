#!/usr/bin/env python3
"""Offline Rocq / Coq axiom, admit & kernel audit helper for shrincs.review runner VMs.

Stdlib only (Python 3.12+). Scans Rocq/Coq proof files under `proofs/rocq/` (or specified paths) for:
  1. Static forbidden constructs outside nested `(* ... *)` comments (rejecting any file/directory symlinks):
     - `Admitted`, `admit`, `give_up`
     - `Axiom`/`Axioms`, `Parameter`/`Parameters`, `Conjecture`/`Conjectures`
     - Global (outside `Section ... End`) `Variable`/`Variables`/`Hypothesis`/`Hypotheses`
     - `Declare ML Module`, `Load`, `Redirect`, `Extract`/`Extraction`
     - `Unsafe`, `bypass_check`, `Unset Guard/Positivity/Universe Checking`, `Type in Type`
     - Unsafe flags (`-type-in-type`, `-bypass-qed`, `-impredicative-set`, `-indices-matter`, `-allow-sprop`)
       in `.v`, `_CoqProject`, and `_RocqProject` files.
  2. Optional dynamic kernel & assumption audit (`--run-rocq`):
     - Runs `rocqchk` or `coqchk` over compiled `.vo` modules (failing closed if neither is installed!).
     - Runs `Print Assumptions` across all declared theorems/lemmas/definitions in each compiled module,
       asserting every checked declaration is `Closed under the global context` (zero axioms / admits).

Outputs a structured JSON summary to stdout and exits 0 iff zero violations are found.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

VALID_MODULE_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_']*(?:\.[A-Za-z_][A-Za-z0-9_']*)*$")

ADMITTED_RE = re.compile(r"\bAdmitted\b")
ADMIT_TACTIC_RE = re.compile(r"\b(admit|give_up)\b")
_MODIFIER_PREFIX = (
    r"(?:(?:Local|Global|Export|export|local|global|Program|Polymorphic|Monomorphic"
    r"|Time|Timeout\s+\d+|Cumulative|NonCumulative|Private|Canonical|Coercion|Opaque|Transparent)\s+)*"
)

AXIOM_CMD_RE = re.compile(
    r"(?:\A|(?<=[\s.;]))" + _MODIFIER_PREFIX + r"(Axioms?|Parameters?|Conjectures?)\b"
)
DECLARE_ML_RE = re.compile(r"\bDeclare\s+ML\s+Module\b")
VERNAC_IO_RE = re.compile(
    r"(?:\A|(?<=\.))\s*" + _MODIFIER_PREFIX + r"(Load|Redirect)\b"
)
EXTRACT_RE = re.compile(
    r"(?:\A|(?<=\.))\s*(?:(?:Recursive|Separate)\s+)?" + _MODIFIER_PREFIX + r"(Extract(?:ion)?)\b"
)
UNSAFE_RE = re.compile(
    r"\b(Unsafe|bypass_check)\b|\bUnset\s+(?:Guard|Positivity|Universe)\s+Checking\b"
)
TYPE_IN_TYPE_RE = re.compile(r"\bType\s+in\s+Type\b")
UNSAFE_FLAG_RE = re.compile(
    r"(?<![\w-])(-type-in-type|-bypass-qed|-impredicative-set|-indices-matter|-allow-sprop)(?![\w-])"
)

SECTION_OR_VAR_RE = re.compile(
    r"(?:\A|(?<=\.))\s*(" + _MODIFIER_PREFIX + r")(Section|End|Variables?|Hypothes(?:is|es)|Context)\b"
    r"(?:\s+([A-Za-z_][A-Za-z0-9_']*))?"
)
DECL_RE = re.compile(
    r"(?:\A|(?<=\.))\s*" + _MODIFIER_PREFIX
    + r"(?:Theorem|Lemma|Proposition|Corollary|Fact|Remark|Example|Definition|SubClass|Fixpoint|CoFixpoint"
    + r"|Instance|Structure|Canonical|Coercion(?![^.]*>->)|Let|Equations|Function|Derive)\s+"
    + r"([A-Za-z_][A-Za-z0-9_']*)"
)
ANONYMOUS_GOAL_RE = re.compile(r"(?:\A|(?<=\.))\s*" + _MODIFIER_PREFIX + r"Goal\b")
PROOF_BODY_RE = re.compile(r"(?:\A|(?<=\.))\s*(?:Proof|Qed|Defined)\b")
PROOF_END_RE = re.compile(r"(?:\A|(?<=\.))\s*(?:Qed|Defined)\b")
PREBUILT_ROCQ_SUFFIXES = {".vo", ".vos", ".vok", ".vio", ".glob"}
PROJECT_FILE_NAMES = {"_CoqProject", "_RocqProject"}


class SymlinkError(ValueError):
    """Raised when a symlink is encountered inside a scanned Rocq tree."""

    def __init__(self, violations: list[dict]):
        super().__init__(f"symlink(s) rejected: {len(violations)}")
        self.violations = violations


def _string_end(src: str, i: int) -> int:
    """Return index past closing quote for a Rocq/Coq string literal (`\"\"` escapes quote)."""
    j = i + 1
    n = len(src)
    while j < n:
        if src[j] == '"':
            if j + 1 < n and src[j + 1] == '"':
                j += 2
                continue
            return j + 1
        j += 1
    return n


def strip_rocq_comments(src: str) -> str:
    """Blank nested Rocq/Coq `(* ... *)` comments while preserving offsets, newlines, and strings."""
    out: list[str] = []
    i = 0
    n = len(src)
    depth = 0
    while i < n:
        ch = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if depth > 0:
            if ch == '"':
                end = _string_end(src, i)
                for k in range(i, end):
                    out.append("\n" if src[k] == "\n" else " ")
                i = end
            elif ch == "(" and nxt == "*":
                depth += 1
                out.append("  ")
                i += 2
            elif ch == "*" and nxt == ")":
                depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
            continue
        if ch == '"':
            end = _string_end(src, i)
            out.append(src[i:end])
            i = end
            continue
        if ch == "(" and nxt == "*":
            depth = 1
            out.append("  ")
            i += 2
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def mask_rocq_strings(src: str) -> str:
    """Blank Rocq/Coq string literal contents while preserving offsets and newlines."""
    out = list(src)
    i = 0
    n = len(src)
    while i < n:
        if src[i] == '"':
            end = _string_end(src, i)
            for k in range(i, end):
                if out[k] != "\n":
                    out[k] = " "
            i = end
            continue
        i += 1
    return "".join(out)


def strip_rocq_attributes(src: str) -> tuple[str, list[tuple[int, str]]]:
    """Blank balanced Rocq `#[...]` attribute blocks while preserving offsets and newlines.

    Also returns `(end_offset, inner_text)` for each stripped attribute block so callers can inspect
    locality attributes (`global`, `export`) preceding a command.
    """
    out = list(src)
    attrs: list[tuple[int, str]] = []
    i = 0
    n = len(src)
    while i < n:
        if src[i] == "#" and i + 1 < n and src[i + 1] == "[":
            depth = 0
            j = i + 1
            while j < n:
                if src[j] == "[":
                    depth += 1
                elif src[j] == "]":
                    depth -= 1
                    if depth == 0:
                        j += 1
                        break
                j += 1
            inner = src[i + 2 : max(i + 2, j - 1)]
            attrs.append((j, inner))
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        i += 1
    return "".join(out), attrs


def _has_global_or_export_attr(attrs: list[tuple[int, str]], src: str, cmd_pos: int) -> bool:
    for end_pos, inner in attrs:
        if end_pos <= cmd_pos and src[end_pos:cmd_pos].strip() == "":
            if re.search(r"\b(?:global|export)\b", inner, re.IGNORECASE):
                return True
    return False


def _line_of(src: str, pos: int) -> int:
    return src.count("\n", 0, pos) + 1


def scan_project_file(path: Path) -> list[dict]:
    if path.is_symlink():
        return [{
            "file": str(path),
            "line": 0,
            "kind": "symlink-rejected",
            "detail": "symlinks are forbidden under Rocq proof trees",
        }]
    text = path.read_text(encoding="utf-8", errors="replace")
    violations: list[dict] = []
    for line_no, raw_line in enumerate(text.splitlines(), start=1):
        line = raw_line.split("#", 1)[0]
        for m in UNSAFE_FLAG_RE.finditer(line):
            violations.append({
                "file": str(path),
                "line": line_no,
                "kind": "unsafe-flag",
                "detail": f"unsafe Rocq/Coq compiler flag `{m.group(1)}`",
            })
    return violations


def scan_file(path: Path) -> list[dict]:
    if path.is_symlink():
        return [{
            "file": str(path),
            "line": 0,
            "kind": "symlink-rejected",
            "detail": "symlinks are forbidden under Rocq proof trees",
        }]
    text = path.read_text(encoding="utf-8", errors="replace")
    cleaned = strip_rocq_comments(text)
    code_view = mask_rocq_strings(cleaned)
    attr_stripped, attr_blocks = strip_rocq_attributes(code_view)
    violations: list[dict] = []

    for m in ADMITTED_RE.finditer(code_view):
        violations.append({
            "file": str(path),
            "line": _line_of(code_view, m.start()),
            "kind": "admitted",
            "detail": "forbidden `Admitted`",
        })
    for m in ADMIT_TACTIC_RE.finditer(code_view):
        violations.append({
            "file": str(path),
            "line": _line_of(code_view, m.start()),
            "kind": "admit",
            "detail": f"forbidden `{m.group(1)}`",
        })
    for m in AXIOM_CMD_RE.finditer(attr_stripped):
        kw = m.group(1)
        low = kw.lower()
        kind = "custom-axiom" if low.startswith("axiom") else "parameter" if low.startswith("parameter") else "conjecture"
        violations.append({
            "file": str(path),
            "line": _line_of(attr_stripped, m.start(1)),
            "kind": kind,
            "detail": f"forbidden `{kw}` declaration",
        })

    # Track Section ... End nesting so global Variable/Hypothesis/Context forms (and Global/#[global]/#[export]
    # overrides or unclosed Sections) are rejected while properly closed Section-local assumptions remain valid.
    section_stack: list[tuple[str, list[tuple[int, str]]]] = []
    for m in SECTION_OR_VAR_RE.finditer(attr_stripped):
        mods = m.group(1) or ""
        kw = m.group(2)
        ident = m.group(3) or ""
        line_no = _line_of(attr_stripped, m.start(2))
        if kw == "Section":
            if ident:
                section_stack.append((ident, []))
        elif kw == "End":
            if ident and section_stack and section_stack[-1][0] == ident:
                section_stack.pop()
        else:
            desc = f"{kw} {ident}".strip()
            forced_global = bool(re.search(r"\b(?:Global|Export|global|export)\b", mods)) or _has_global_or_export_attr(
                attr_blocks, attr_stripped, m.start(2)
            )
            if not section_stack or forced_global:
                violations.append({
                    "file": str(path),
                    "line": line_no,
                    "kind": "global-variable",
                    "detail": f"global `{desc}` acts as an axiom outside a Section",
                })
            else:
                section_stack[-1][1].append((line_no, desc))
    for sec_name, pending_vars in section_stack:
        for line_no, desc in pending_vars:
            violations.append({
                "file": str(path),
                "line": line_no,
                "kind": "global-variable",
                "detail": f"`{desc}` inside unclosed Section `{sec_name}`",
            })

    for m in DECLARE_ML_RE.finditer(code_view):
        violations.append({
            "file": str(path),
            "line": _line_of(code_view, m.start()),
            "kind": "declare-ml-module",
            "detail": "forbidden `Declare ML Module`",
        })
    for m in VERNAC_IO_RE.finditer(attr_stripped):
        kw = m.group(1)
        violations.append({
            "file": str(path),
            "line": _line_of(attr_stripped, m.start(1)),
            "kind": kw.lower(),
            "detail": f"forbidden `{kw}` command",
        })
    for m in EXTRACT_RE.finditer(attr_stripped):
        violations.append({
            "file": str(path),
            "line": _line_of(attr_stripped, m.start(1)),
            "kind": "extract",
            "detail": f"forbidden `{m.group(1)}` command",
        })
    for m in UNSAFE_RE.finditer(code_view):
        violations.append({
            "file": str(path),
            "line": _line_of(code_view, m.start()),
            "kind": "unsafe",
            "detail": f"forbidden `{m.group(0)}`",
        })
    for m in TYPE_IN_TYPE_RE.finditer(code_view):
        violations.append({
            "file": str(path),
            "line": _line_of(code_view, m.start()),
            "kind": "type-in-type",
            "detail": "forbidden `Type in Type`",
        })
    for m in UNSAFE_FLAG_RE.finditer(code_view):
        violations.append({
            "file": str(path),
            "line": _line_of(code_view, m.start(1)),
            "kind": "unsafe-flag",
            "detail": f"unsafe Rocq/Coq compiler flag `{m.group(1)}`",
        })
    return violations


def _walk_rocq_targets(targets: list[str]) -> tuple[list[Path], list[Path], list[dict]]:
    """Collect `.v` files and project files via `os.walk(..., followlinks=False)`, rejecting symlinks."""
    v_files: list[Path] = []
    project_files: list[Path] = []
    symlink_violations: list[dict] = []
    seen_symlinks: set[str] = set()

    def record_symlink(p: Path, detail: str) -> None:
        key = str(p)
        if key not in seen_symlinks:
            seen_symlinks.add(key)
            symlink_violations.append({
                "file": key,
                "line": 0,
                "kind": "symlink-rejected",
                "detail": detail,
            })

    for t in targets:
        p = Path(t)
        if p.is_symlink():
            record_symlink(p, "target path is a symlink")
            continue
        if p.is_file():
            if p.suffix == ".v":
                v_files.append(p)
            elif p.name in PROJECT_FILE_NAMES:
                project_files.append(p)
            continue
        if p.is_dir():
            for dirpath, dirnames, filenames in os.walk(p, topdown=True, followlinks=False):
                kept_dirs: list[str] = []
                for dname in sorted(dirnames):
                    dp = Path(dirpath) / dname
                    if dp.is_symlink():
                        record_symlink(dp, "directory symlink inside Rocq tree")
                    else:
                        kept_dirs.append(dname)
                dirnames[:] = kept_dirs
                for fname in sorted(filenames):
                    fp = Path(dirpath) / fname
                    if fp.is_symlink():
                        record_symlink(fp, "file symlink inside Rocq tree")
                    elif fp.suffix == ".v":
                        v_files.append(fp)
                    elif fp.name in PROJECT_FILE_NAMES:
                        project_files.append(fp)
    return sorted(set(v_files)), sorted(set(project_files)), symlink_violations


def collect_rocq_files(targets: list[str]) -> list[Path]:
    v_files, _proj, symlink_violations = _walk_rocq_targets(targets)
    if symlink_violations:
        raise SymlinkError(symlink_violations)
    return v_files


def extract_declarations(path: Path) -> list[str]:
    text = path.read_text(encoding="utf-8", errors="replace")
    code_view = mask_rocq_strings(strip_rocq_comments(text))
    attr_stripped, _ = strip_rocq_attributes(code_view)
    return list(dict.fromkeys(m.group(1) for m in DECL_RE.finditer(attr_stripped)))


def parse_rocqchk_axioms(chk_out: str) -> list[str]:
    """Extract global axioms reported under `* Axioms:` in `rocqchk -o` / `coqchk -o` output.

    Returns an empty list iff no `* Axioms:` section is present or it explicitly states `<none>`.
    """
    lines = chk_out.splitlines()
    axioms: list[str] = []
    i = 0
    while i < len(lines):
        stripped = lines[i].strip()
        m = re.match(r"^\*\s*Axioms\s*:\s*(.*)$", stripped)
        if not m:
            i += 1
            continue
        inline = m.group(1).strip()
        if inline == "<none>":
            i += 1
            continue
        if inline:
            axioms.append(inline)
        i += 1
        found_section_item = bool(inline)
        while i < len(lines):
            sub = lines[i].strip()
            if sub.startswith("*") or sub.startswith("==="):
                break
            if sub:
                if sub != "<none>":
                    axioms.append(sub)
                found_section_item = True
            i += 1
        if not found_section_item:
            axioms.append("<unparsed-axioms-block>")
    return axioms


def run_rocq_kernel_check(rocq_dir: Path, files: list[Path]) -> list[dict]:
    """Run `rocqchk`/`coqchk` kernel verification and `Print Assumptions` across compiled modules."""
    if rocq_dir.is_symlink():
        return [{
            "file": str(rocq_dir),
            "line": 0,
            "kind": "symlink-rejected",
            "detail": "rocq-dir must not be a symlink",
        }]
    checker = shutil.which("rocqchk") or shutil.which("coqchk")
    if not checker:
        return [{
            "file": str(rocq_dir),
            "line": 0,
            "kind": "toolchain-missing",
            "detail": "neither `rocqchk` nor `coqchk` found on PATH",
        }]

    rocq_bin = shutil.which("rocq")
    coqc_bin = shutil.which("coqc")
    compiler_cmd = [rocq_bin, "compile"] if rocq_bin else ([coqc_bin] if coqc_bin else None)

    resolved_root = rocq_dir.resolve()
    violations: list[dict] = []

    for f in files:
        if f.is_symlink():
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "symlink-rejected",
                "detail": "symlinks are forbidden under Rocq proof trees",
            })
            continue
        try:
            rel = f.resolve().relative_to(resolved_root)
        except ValueError:
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "outside-rocq-dir",
                "detail": f"file is outside {rocq_dir}",
            })
            continue
        mod = ".".join(rel.with_suffix("").parts)
        if not VALID_MODULE_RE.fullmatch(mod):
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "invalid-module-name",
                "detail": f"unsafe Rocq module name `{mod}`",
            })
            continue
        vo_path = f.with_suffix(".vo")
        if vo_path.is_symlink() or not vo_path.is_file():
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "missing-vo",
                "detail": f"compiled object `{vo_path.name}` missing or symlinked",
            })
            continue

        # 1. Independent kernel check (`rocqchk -o` / `coqchk -o`), rejecting any global `* Axioms:` other than `<none>`.
        chk_proc = subprocess.run(
            [checker, "-o", "-Q", str(resolved_root), "", mod],
            cwd=str(resolved_root),
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=180,
        )
        chk_out = chk_proc.stdout.decode("utf-8", errors="replace")
        if chk_proc.returncode != 0:
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "kernel-check-failed",
                "detail": f"{Path(checker).name} exited {chk_proc.returncode}: {chk_out.strip()[:200]}",
            })
            continue
        chk_axioms = parse_rocqchk_axioms(chk_out)
        if chk_axioms:
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "kernel-axioms-detected",
                "detail": f"{Path(checker).name} -o reported global axioms: {', '.join(chk_axioms)[:200]}",
            })
            continue

        # 2. `Print Assumptions` check across all declared theorems/lemmas/definitions/instances.
        raw_text = f.read_text(encoding="utf-8", errors="replace")
        code_view = mask_rocq_strings(strip_rocq_comments(raw_text))
        attr_stripped, _ = strip_rocq_attributes(code_view)
        if ANONYMOUS_GOAL_RE.search(attr_stripped):
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "anonymous-goal-rejected",
                "detail": "anonymous `Goal` declarations cannot be audited with `Print Assumptions`; use a named Theorem/Lemma",
            })
            continue
        decls = extract_declarations(f)
        proof_end_count = len(PROOF_END_RE.findall(attr_stripped))
        if len(decls) < proof_end_count or (not decls and PROOF_BODY_RE.search(attr_stripped)):
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "unaudited-proof-declarations",
                "detail": (
                    f"extracted {len(decls)} named declaration(s) but found {proof_end_count} "
                    "Qed/Defined proof block(s) for `Print Assumptions`"
                ),
            })
            continue
        if not decls:
            continue
        if not compiler_cmd:
            violations.append({
                "file": str(f),
                "line": 0,
                "kind": "toolchain-missing",
                "detail": "neither `rocq` nor `coqc` found on PATH for `Print Assumptions` audit",
            })
            continue
        with tempfile.TemporaryDirectory(prefix="shrincs-rocq-audit-") as td:
            audit_v = Path(td) / "ShrincsAssumptionsAudit.v"
            lines = [f"Require Import {mod}."] + [f"Print Assumptions {mod}.{d}." for d in decls]
            audit_v.write_text("\n".join(lines) + "\n", encoding="utf-8")
            proc = subprocess.run(
                [*compiler_cmd, "-Q", str(resolved_root), "", str(audit_v)],
                cwd=td,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                timeout=180,
            )
            out = proc.stdout.decode("utf-8", errors="replace")
            if proc.returncode != 0:
                violations.append({
                    "file": str(f),
                    "line": 0,
                    "kind": "assumptions-check-failed",
                    "detail": f"Print Assumptions exited {proc.returncode}: {out.strip()[:200]}",
                })
                continue
            closed_count = out.count("Closed under the global context")
            has_non_closed = (
                "Axioms:" in out
                or "Opaque constants under the global context" in out
                or "Section Variables" in out
                or closed_count < len(decls)
            )
            if has_non_closed:
                violations.append({
                    "file": str(f),
                    "line": 0,
                    "kind": "non-closed-assumptions",
                    "detail": (
                        f"expected {len(decls)} closed assumptions, got {closed_count}: "
                        f"{out.strip()[:200]}"
                    ),
                })
    return violations


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Check Rocq/Coq files for Admitted/Axiom/unsafe constructs.")
    ap.add_argument("targets", nargs="*", default=["proofs/rocq"], help="Rocq files or directories to audit")
    ap.add_argument("--rocq-dir", default="proofs/rocq", help="Rocq proof root directory")
    ap.add_argument("--run-rocq", action="store_true", help="Also run rocqchk/coqchk and Print Assumptions")
    args = ap.parse_args(argv)

    v_files, project_files, violations = _walk_rocq_targets(args.targets)
    for pf in project_files:
        violations.extend(scan_project_file(pf))
    for vf in v_files:
        violations.extend(scan_file(vf))
    if args.run_rocq and v_files:
        violations.extend(run_rocq_kernel_check(Path(args.rocq_dir), v_files))

    summary = {
        "schema": "shrincs-rocq-axioms/1",
        "files_checked": len(v_files),
        "passed": len(v_files) if not violations else max(0, len(v_files) - len({v["file"] for v in violations})),
        "failed": len({v["file"] for v in violations}),
        "skipped": 0,
        "total": len(v_files),
        "violations": violations,
    }
    print(json.dumps(summary, sort_keys=True))
    return 0 if not violations else 1


if __name__ == "__main__":
    sys.exit(main())
