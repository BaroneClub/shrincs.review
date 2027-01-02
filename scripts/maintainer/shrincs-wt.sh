#!/usr/bin/env bash
# Fast platform-sparse worktree, shallow sync, and on-demand PR/record review helper
# for shrincsnet/shrincs.review.
#
# Excludes the 425k+ swarm record files (/tasks/, /graveyard/, /findings/, /reviews/) by default
# via --no-cone sparse-checkout (matching PLATFORM_PATHS in .github/workflows/ci.yml so nested test
# fixtures stay intact), uses --depth=1 --no-tags --filter=blob:none fetches so Git never downloads
# hundreds of multi-MB intermediate merge-train trees, and lets reviewers inspect or materialize
# individual PRs and records on demand inside isolated per-worktree sparse configs.
set -euo pipefail

BASE="${SHRINCS_BASE_REPO:-$HOME/.local/share/shrincs-base}"
REPO_URL="${SHRINCS_REPO_URL:-https://github.com/shrincsnet/shrincs.review.git}"
SKIP_INSTALL="${SHRINCS_SKIP_INSTALL:-0}"
PLATFORM_SPARSE=$'/*\n!/tasks/\n!/graveyard/\n!/findings/\n!/reviews/'

usage() {
  cat <<'EOF'
Usage:
  shrincs-wt.sh <dir> [branch]          Create a platform-sparse worktree off origin/main (~1-4s)
  shrincs-wt.sh create <dir> [branch]   Same as above (tracks remote <branch> if present, else branches from origin/main)
  shrincs-wt.sh sync [dir]              Fast --depth=1 fetch of origin/main + rebase/advance (replaces slow `git pull`)
  shrincs-wt.sh pull [dir]              Alias for `sync`
  shrincs-wt.sh pr <number> [dir]       Fetch pull/<number>/head and materialize only that PR's touched record files
  shrincs-wt.sh show <path> [ref]       Print any merged record (default ref: origin/main) without checking out 425k files
  shrincs-wt.sh records <path...>       Materialize specific record files/dirs in the current worktree only
  shrincs-wt.sh clone <dir> [branch]    Standalone shallow blobless platform-sparse clone (when isolated .git is required)
  shrincs-wt.sh rm <dir>                Remove a worktree attached to SHRINCS_BASE_REPO
  shrincs-wt.sh ls                      List worktrees attached to SHRINCS_BASE_REPO

Environment:
  SHRINCS_BASE_REPO     Shared local blobless base clone (default: ~/.local/share/shrincs-base)
  SHRINCS_REPO_URL      Upstream git URL (default: https://github.com/shrincsnet/shrincs.review.git)
  SHRINCS_SKIP_INSTALL  Set to 1 to skip `bun install --frozen-lockfile --ignore-scripts`

Platform unit tests in sparse worktrees:
  bun run test --project fast --project integration --project process --project isolated
EOF
}

abs_path() {
  local p="$1"
  if [[ -d "$p" ]]; then
    (cd "$p" && pwd -P)
    return
  fi
  local parent base
  parent="$(dirname "$p")"
  base="$(basename "$p")"
  if [[ -d "$parent" ]]; then
    printf '%s/%s\n' "$(cd "$parent" && pwd -P)" "$base"
  elif [[ "$p" == /* ]]; then
    printf '%s\n' "${p%/}"
  else
    printf '%s/%s\n' "$PWD" "${p%/}"
  fi
}

with_base_lock() {
  mkdir -p "$BASE/.git"
  if command -v flock >/dev/null 2>&1; then
    (
      flock -w 120 9
      "$@"
    ) 9>"$BASE/.git/shrincs-wt.lock"
  else
    "$@"
  fi
}

ensure_base() {
  mkdir -p "$(dirname "$BASE")"
  if [[ ! -d "$BASE/.git" ]]; then
    git clone --filter=blob:none --no-checkout --single-branch --branch main --depth=1 "$REPO_URL" "$BASE"
    git -C "$BASE" config remote.origin.fetch '+refs/heads/main:refs/remotes/origin/main'
    git -C "$BASE" config fetch.prune true
    git -C "$BASE" config extensions.worktreeConfig true
    printf '%s\n' "$PLATFORM_SPARSE" | git -C "$BASE" sparse-checkout set --no-cone --stdin
    git -C "$BASE" -c checkout.workers=0 checkout --quiet --detach origin/main
    git -C "$BASE" branch -D main >/dev/null 2>&1 || true
  else
    git -C "$BASE" config extensions.worktreeConfig true
  fi
}

refresh_base_locked() {
  git -C "$BASE" config remote.origin.fetch '+refs/heads/main:refs/remotes/origin/main'
  git -C "$BASE" config extensions.worktreeConfig true
  git -C "$BASE" fetch --quiet --depth=1 --no-tags --prune --filter=blob:none \
    origin '+refs/heads/main:refs/remotes/origin/main'
  printf '%s\n' "$PLATFORM_SPARSE" | git -C "$BASE" sparse-checkout set --no-cone --stdin
  git -C "$BASE" -c checkout.workers=0 checkout --quiet --detach origin/main
  git -C "$BASE" branch -D main >/dev/null 2>&1 || true
}

refresh_base() {
  ensure_base
  with_base_lock refresh_base_locked
}

normalize_rel_path() {
  local p="$1"
  p="${p#./}"
  p="${p#/}"
  printf '%s' "$p"
}

is_excluded_record_path() {
  local p="$1"
  [[ "$p" == tasks/* || "$p" == graveyard/* || "$p" == findings/* || "$p" == reviews/* ]]
}

apply_worktree_sparse() {
  local wt="$1"
  shift
  {
    printf '%s\n' "$PLATFORM_SPARSE"
    local p clean
    for p in "$@"; do
      [[ -n "$p" ]] || continue
      clean="$(normalize_rel_path "$p")"
      [[ -n "$clean" ]] || continue
      if [[ "$clean" == */ ]]; then
        printf '/%s\n/%s**\n' "$clean" "$clean"
      else
        printf '/%s\n' "$clean"
      fi
    done
  } | git -C "$wt" sparse-checkout set --no-cone --stdin
}

install_deps() {
  local target="$1"
  if [[ "$SKIP_INSTALL" == "1" ]]; then
    return 0
  fi
  if [[ -f "$target/package.json" ]] && command -v bun >/dev/null 2>&1; then
    (cd "$target" && bun install --frozen-lockfile --ignore-scripts --silent)
  fi
}

cmd_create() {
  local dir="${1:?missing target directory}"
  local branch="${2:-}"
  dir="$(abs_path "$dir")"

  if [[ -e "$dir" ]]; then
    echo "error: target path already exists: $dir" >&2
    exit 1
  fi

  refresh_base
  local base_sha
  base_sha="$(git -C "$BASE" rev-parse origin/main)"

  if [[ -z "$branch" ]]; then
    git -C "$BASE" worktree add --no-checkout --detach "$dir" origin/main
  elif git -C "$BASE" show-ref --verify --quiet "refs/heads/$branch"; then
    git -C "$BASE" worktree add --no-checkout "$dir" "$branch"
  elif git ls-remote --exit-code --heads "$REPO_URL" "$branch" >/dev/null 2>&1; then
    git -C "$BASE" fetch --quiet --no-tags --filter=blob:none --depth=1 \
      origin "+refs/heads/$branch:refs/remotes/origin/$branch"
    git -C "$BASE" worktree add --no-checkout --track -b "$branch" "$dir" "origin/$branch"
  else
    git -C "$BASE" worktree add --no-checkout --no-track -b "$branch" "$dir" origin/main
    git -C "$dir" config "branch.$branch.shrincsBase" "$base_sha"
  fi

  apply_worktree_sparse "$dir"
  git -C "$dir" -c checkout.workers=0 checkout -q -f
  install_deps "$dir"
  echo "Ready: $dir ($(git -C "$dir" rev-parse --short HEAD)${branch:+, branch $branch})"
}

cmd_sync() {
  local dir="${1:-$PWD}"
  dir="$(abs_path "$dir")"

  local cur_branch old_main fork_base
  cur_branch="$(git -C "$dir" symbolic-ref --quiet --short HEAD || true)"
  old_main="$(git -C "$dir" rev-parse --verify --quiet refs/remotes/origin/main || true)"
  fork_base=""
  if [[ -n "$cur_branch" && -n "$old_main" ]]; then
    fork_base="$(git -C "$dir" merge-base HEAD "$old_main" 2>/dev/null || true)"
  fi
  if [[ -z "$fork_base" && -n "$cur_branch" ]]; then
    fork_base="$(git -C "$dir" config --get "branch.$cur_branch.shrincsBase" 2>/dev/null || true)"
  fi

  # Shallow --depth=1 fetch skips downloading hundreds of multi-MB intermediate 425k-entry merge-train trees.
  git -C "$dir" fetch --depth=1 --no-tags --filter=blob:none \
    origin '+refs/heads/main:refs/remotes/origin/main'
  local new_main
  new_main="$(git -C "$dir" rev-parse refs/remotes/origin/main)"

  if [[ -n "$(git -C "$dir" status --porcelain --untracked-files=no)" ]]; then
    if [[ -n "$cur_branch" && -n "$fork_base" ]]; then
      git -C "$dir" config "branch.$cur_branch.shrincsBase" "$fork_base"
    fi
    echo "Fetched origin/main (${new_main:0:8}); working tree has tracked changes, skipping rebase/checkout."
    return 0
  fi

  if [[ -z "$cur_branch" ]]; then
    git -C "$dir" -c checkout.workers=0 checkout --quiet --detach origin/main
    echo "Detached HEAD updated to origin/main ($(git -C "$dir" rev-parse --short HEAD))."
  elif [[ "$cur_branch" == "main" ]]; then
    git -C "$dir" -c checkout.workers=0 reset --hard origin/main
  elif [[ -n "$fork_base" ]]; then
    if [[ "$(git -C "$dir" rev-parse HEAD)" == "$fork_base" ]]; then
      git -C "$dir" -c checkout.workers=0 reset --hard origin/main
    else
      git -C "$dir" -c checkout.workers=0 rebase --onto origin/main "$fork_base"
    fi
    git -C "$dir" config "branch.$cur_branch.shrincsBase" "$new_main"
  else
    git -C "$dir" -c checkout.workers=0 rebase origin/main
    git -C "$dir" config "branch.$cur_branch.shrincsBase" "$new_main"
  fi
}

collect_pr_record_paths() {
  local repo="$1"
  local pr_ref="$2"
  local raw_paths=""
  if GIT_NO_LAZY_FETCH=1 git -C "$repo" rev-parse --verify --quiet "${pr_ref}~1" >/dev/null 2>&1; then
    raw_paths="$(GIT_NO_LAZY_FETCH=1 git -C "$repo" diff --name-only --no-renames "${pr_ref}~1" "$pr_ref")"
  else
    raw_paths="$(GIT_NO_LAZY_FETCH=1 git -C "$repo" diff-tree --root --no-commit-id --name-only -r "$pr_ref")"
  fi
  local line
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    if is_excluded_record_path "$line"; then
      printf '%s\n' "$line"
    fi
  done <<<"$raw_paths"
}

cmd_pr() {
  local pr="${1:?missing PR number}"
  local dir="${2:-}"
  if [[ ! "$pr" =~ ^[1-9][0-9]*$ ]]; then
    echo "error: invalid PR number: $pr" >&2
    exit 1
  fi
  local pr_ref="refs/remotes/origin/pr/$pr"
  local pr_branch="pr-$pr"

  if [[ -n "$dir" ]]; then
    dir="$(abs_path "$dir")"
    if [[ -e "$dir" ]]; then
      echo "error: target path already exists: $dir" >&2
      exit 1
    fi
    refresh_base
    git -C "$BASE" fetch --quiet --depth=2 --no-tags --filter=blob:none \
      origin "+refs/pull/$pr/head:$pr_ref"
    local -a rec_paths=()
    while IFS= read -r p; do
      [[ -n "$p" ]] && rec_paths+=("$p")
    done < <(collect_pr_record_paths "$BASE" "$pr_ref")

    git -C "$BASE" worktree add --no-checkout -B "$pr_branch" "$dir" "$pr_ref"
    apply_worktree_sparse "$dir" "${rec_paths[@]}"
    git -C "$dir" -c checkout.workers=0 checkout -q -f
    install_deps "$dir"
    echo "Ready PR #$pr worktree: $dir ($(git -C "$dir" rev-parse --short HEAD), branch $pr_branch, ${#rec_paths[@]} record path(s) materialized)"
  else
    local wt="$PWD"
    if [[ -n "$(git -C "$wt" status --porcelain --untracked-files=no)" ]]; then
      echo "error: working tree has uncommitted tracked changes; pass a target directory or stash/commit first." >&2
      exit 1
    fi
    git -C "$wt" config extensions.worktreeConfig true
    git -C "$wt" fetch --quiet --depth=2 --no-tags --filter=blob:none \
      origin "+refs/pull/$pr/head:$pr_ref"
    local -a rec_paths=()
    while IFS= read -r p; do
      [[ -n "$p" ]] && rec_paths+=("$p")
    done < <(collect_pr_record_paths "$wt" "$pr_ref")

    apply_worktree_sparse "$wt" "${rec_paths[@]}"
    git -C "$wt" -c checkout.workers=0 checkout -q -B "$pr_branch" "$pr_ref"
    echo "Checked out PR #$pr ($(git -C "$wt" rev-parse --short HEAD), branch $pr_branch, ${#rec_paths[@]} record path(s) materialized)"
  fi
}

cmd_show() {
  local path="${1:?missing repository file path (e.g. findings/FND-123456.md)}"
  local ref="${2:-origin/main}"
  local clean
  clean="$(normalize_rel_path "$path")"

  local repo="$PWD"
  if ! git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    ensure_base
    repo="$BASE"
  fi
  git -C "$repo" show "${ref}:${clean}"
}

cmd_records() {
  if [[ $# -eq 0 ]]; then
    echo "error: specify at least one record path to materialize (e.g. findings/FND-123456.md)" >&2
    exit 1
  fi
  local wt="$PWD"
  git -C "$wt" config extensions.worktreeConfig true
  local existing=""
  if git -C "$wt" config --bool --get core.sparseCheckout >/dev/null 2>&1; then
    existing="$(git -C "$wt" sparse-checkout list 2>/dev/null || true)"
  fi
  {
    if [[ -n "$existing" ]]; then
      printf '%s\n' "$existing"
    else
      printf '%s\n' "$PLATFORM_SPARSE"
    fi
    local p clean
    for p in "$@"; do
      clean="$(normalize_rel_path "$p")"
      [[ -n "$clean" ]] || continue
      if [[ "$clean" == */ ]]; then
        printf '/%s\n/%s**\n' "$clean" "$clean"
      else
        printf '/%s\n' "$clean"
      fi
    done
  } | git -C "$wt" sparse-checkout set --no-cone --stdin
  git -C "$wt" -c checkout.workers=0 read-tree -mu HEAD
  echo "Materialized $# record path pattern(s) in $wt"
}

cmd_clone() {
  local dir="${1:?missing target directory}"
  local branch="${2:-main}"
  dir="$(abs_path "$dir")"

  git clone --filter=blob:none --no-checkout --single-branch --branch "$branch" --depth=1 "$REPO_URL" "$dir"
  git -C "$dir" config remote.origin.fetch '+refs/heads/main:refs/remotes/origin/main'
  git -C "$dir" config fetch.prune true
  git -C "$dir" config extensions.worktreeConfig true
  apply_worktree_sparse "$dir"
  git -C "$dir" -c checkout.workers=0 checkout -q "$branch"
  install_deps "$dir"
  echo "Ready standalone sparse clone: $dir ($(git -C "$dir" rev-parse --short HEAD), branch $branch)"
}

cmd_rm() {
  local dir="${1:?missing worktree directory}"
  dir="$(abs_path "$dir")"
  git -C "$BASE" worktree remove --force "$dir"
  git -C "$BASE" worktree prune
  echo "Removed worktree: $dir"
}

sub="${1:-}"
case "$sub" in
  ""|-h|--help|help)
    usage
    ;;
  create|add|new)
    shift
    cmd_create "$@"
    ;;
  sync|pull)
    shift
    cmd_sync "$@"
    ;;
  pr)
    shift
    cmd_pr "$@"
    ;;
  show)
    shift
    cmd_show "$@"
    ;;
  records|add-records)
    shift
    cmd_records "$@"
    ;;
  clone)
    shift
    cmd_clone "$@"
    ;;
  rm|remove)
    shift
    cmd_rm "$@"
    ;;
  ls|list)
    ensure_base
    git -C "$BASE" worktree list
    ;;
  *)
    cmd_create "$@"
    ;;
esac
