// The text rules of /ask/, with no page and no network, so site/test/ask-text.test.ts can run them: how typed text
// becomes one question or a list, the title a question gets, what the page can refuse by itself, and the plain
// sentence for every refusal the Task API can answer. Used by /js/ask.js as window.shrincsAskText.
(() => {
  const TITLE_MAX = 200;
  const QUESTION_MAX = 1000;
  const WHY_MAX = 1000;
  const TARGETS_MAX = 20;
  const TARGET_ID_RE = /^[A-Z]{3,5}-[A-Za-z0-9.-]{1,120}$/;
  const RECORD_ID_RE = /\b(?:FND|GRV|ASK|QST|TASK|LEAD|SPC|IMP|COD|CON|PIN|REV|COV)-[A-Za-z0-9.-]*[A-Za-z0-9]/;
  const URL_RE = /\b(?:https?|ftp|file|javascript|data):\/\/[^\s)>]+/i;
  const BULLET_RE = /^\s*(?:[-*•–—]+|\d{1,3}[.)])\s+/;
  // The characters the API refuses (checker/src/frontmatter.ts FORBIDDEN_CHARS): they arrive with pasted text and
  // cannot be seen, so the page takes them out.
  // oxlint-disable-next-line no-control-regex
  const HIDDEN_RE = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F\u200B-\u200F\u202A-\u202E\u2060-\u2064\u2066-\u2069\uFEFF\uFFFE\uFFFF]/g;

  const clean = (text) => String(text || "").replace(/\r\n?/g, "\n").replace(HIDDEN_RE, "");
  const asks = (line) => /\?["'”’)\]]*$/.test(line.trim());
  /** The first of several lines is a heading, not a question: it ends in a colon, or it is a few words over lines that all ask. */
  const isHeading = (lines) => lines.length > 2 && !asks(lines[0])
    && (/:$/.test(lines[0]) || (lines[0].split(/\s+/).length <= 4 && !/[.!]$/.test(lines[0]) && lines.slice(1).every(asks)));
  /** A few full sentences that lead to the one line that asks. */
  const leadsToOne = (lines) => lines.length >= 2 && lines.length <= 4 && asks(lines[lines.length - 1])
    && lines.slice(0, -1).every((l) => /[.:]["'”’)\]]*$/.test(l));

  /** Paragraphs that are one question each, with hard line breaks inside (from an email or a BIP draft). */
  const isWrapped = (paragraphs) => paragraphs.length >= 2
    && paragraphs.every((p) => asks(p[p.length - 1]) && p.slice(0, -1).every((l) => !/[.?]["'”’)\]]*$/.test(l)));

  /**
   * One question, or a list: every line is a question of its own, with or without a dash or a question mark. Lines
   * that seem to lead to one question stay together; `joined` says so, because that is a guess: the page shows it
   * before anything is sent, next to the way to split it (`byLine`). `skipped` is a heading left out of a list.
   */
  function splitQuestions(text, byLine = false) {
    const raw = clean(text).trim();
    const bare = (line) => line.replace(BULLET_RE, "").trim();
    const lines = raw.split("\n").map((l) => l.trim()).filter(Boolean);
    if (lines.length < 2) return { items: raw ? [bare(raw)] : [], skipped: null, joined: false };
    const one = { items: [raw], skipped: null, joined: true };

    const bullets = lines.filter((l) => BULLET_RE.test(l));
    if (bullets.length >= 2) {
      // Steps or options of one question: none of them asks anything, a line outside them does.
      if (!byLine && !bullets.some(asks) && lines.some((l) => !BULLET_RE.test(l) && asks(l))) return one;
      const items = [];
      const before = [];
      for (const line of lines) {
        if (BULLET_RE.test(line)) items.push(bare(line));
        else if (!items.length) before.push(line);
        else if (asks(line) && (byLine || asks(items[items.length - 1]))) items.push(line);
        else items[items.length - 1] += " " + line;
      }
      const lead = before.join(" ");
      if (lead && asks(lead)) items.unshift(lead);
      return { items: items.filter(Boolean), skipped: lead && !asks(lead) ? lead : null, joined: false };
    }

    if (byLine) return { items: lines.map(bare), skipped: null, joined: false };
    if (leadsToOne(lines)) return one;
    const headed = isHeading(lines);
    const paragraphs = raw.split(/\n\s*\n/).map((p) => p.split("\n").map((l) => l.trim()).filter(Boolean));
    if (headed) paragraphs[0].shift();
    const parts = paragraphs.filter((p) => p.length);
    const items = parts.flatMap((p) => (leadsToOne(p) || isWrapped(parts) ? [p.join(" ")] : p)).map(bare);
    return items.length > 1 ? { items, skipped: headed ? lines[0] : null, joined: false } : one;
  }

  function cut(text, max) {
    if (text.length <= max) return text;
    const head = text.slice(0, max - 1);
    const space = head.lastIndexOf(" ");
    return (space > max / 2 ? head.slice(0, space) : head).replace(/[\s,;:.–—-]+$/, "") + "…";
  }

  /** The title the API needs: the first sentence that asks something, or the start of the text. */
  function titleOf(question) {
    const flat = clean(question).replace(/\s+/g, " ").trim();
    const sentences = [];
    let start = 0;
    const end = /[.?!]["'”’)\]]*(?=\s+["'“‘([]?[A-Z0-9]|$)/g;
    for (let m = end.exec(flat); m; m = end.exec(flat)) {
      const stop = m.index + m[0].length;
      const sentence = flat.slice(start, stop).trim();
      if (/(?:^|[\s(])(?:e\.g|i\.e|cf|vs|no|sec|fig|approx)\.$/i.test(sentence)) continue;
      sentences.push(sentence);
      start = stop;
    }
    const pick = sentences.find(asks) || sentences[0] || flat;
    return cut(pick.length >= 12 ? pick : flat, 140);
  }

  /**
   * What two questions have in common when they are the same text; empty for a text with nothing in it, which is the
   * same as no other. Signs count, in every script: “n+1” is not “n-1”. The server looks for near repeats.
   */
  const plain = (text) => clean(text).toLowerCase().replace(/\s+/g, " ").replace(/[\s.?!…]+$/, "").trim();

  /** What is wrong with a question before anything is sent, or null. */
  function localProblem(row) {
    const question = clean(row.question).trim();
    const title = clean(row.title).trim();
    const why = clean(row.why).trim();
    if (question.length < 3) return { text: "Type a question first." };
    if (question.length > QUESTION_MAX) {
      return { text: "Too long by " + (question.length - QUESTION_MAX) + " characters. Shorten it, or split it into separate questions." };
    }
    if (title.length > TITLE_MAX) return { text: "The title is too long by " + (title.length - TITLE_MAX) + " characters." };
    if (why.length > WHY_MAX) return { text: "“Why it matters” is too long by " + (why.length - WHY_MAX) + " characters." };
    const link = URL_RE.exec(question) || URL_RE.exec(title) || URL_RE.exec(why);
    if (link) return { text: "Web links are not allowed. Remove " + cut(link[0], 60) + " and name the file, section or record instead." };
    const targets = row.targets || [];
    const bad = targets.find((t) => !TARGET_ID_RE.test(t));
    if (bad !== undefined) return { text: "“" + cut(String(bad), 40) + "” is not a record ID. Remove it." };
    if (targets.length > TARGETS_MAX) return { text: "At most " + TARGETS_MAX + " related records. Remove " + (targets.length - TARGETS_MAX) + "." };
    return null;
  }

  /** The page of a record, or null when it has none the page is sure of. */
  function hrefOf(id) {
    if (/^FND-/.test(id)) return "/findings/" + encodeURIComponent(id) + "/";
    if (/^(?:ASK|QST)-/.test(id)) return "/questions/" + encodeURIComponent(id) + "/";
    if (/^(?:GRV|SPC|IMP|COD|CON)-/.test(id)) return "/node/" + encodeURIComponent(id) + "/";
    if (/^TASK-/.test(id)) return "/board/?task=" + encodeURIComponent(id);
    return null;
  }

  const waitText = (seconds) => {
    const s = Math.max(1, Math.ceil(Number(seconds) || 0));
    if (!Number(seconds)) return "Try again in a minute.";
    if (s < 90) return "Try again in " + s + " second" + (s === 1 ? "" : "s") + ".";
    if (s < 5400) return "Try again in " + Math.ceil(s / 60) + " minutes.";
    return "Try again in " + Math.ceil(s / 3600) + " hours.";
  };

  /**
   * The plain sentence for a refusal. `raw` is the API's reason (or a card's validation_warning); `retryAfter` its
   * number of seconds. `about` says whose fault it is: "question" (change the text), "limit" (come back later),
   * "session" (sign in again) or "site".
   */
  function reasonOf(raw, retryAfter) {
    const text = String(raw || "");
    const has = (re) => re.test(text);
    const q = (t, id) => ({ about: "question", text: t, id: id || null });
    if (has(/duplicate/i)) {
      const id = (RECORD_ID_RE.exec(text) || [null])[0];
      return q("We already have this" + (id ? "" : " question") + ". Read it, or change yours so it asks something new.", id);
    }
    if (has(/repeats questions\[\d+\]/i)) return q("Two of these ask the same. Remove one.");
    if (has(/external URLs/i)) {
      const link = (/\(([^)]{1,90})/.exec(text) || [])[1];
      return q("Web links are not allowed. Remove " + (link || "the link") + " and name the file, section or record instead.");
    }
    if (has(/directive or envelope-escape/i)) return q("This text gives orders to an AI. Remove that part and ask a plain question.");
    if (has(/control-or-bidi/i)) return q("This text has hidden characters from a paste. Type it again and send.");
    if (has(/unknown target/i)) {
      const id = (/unknown target\s+([^\s(]+)/i.exec(text) || [])[1];
      return q("We have no record called " + (id || "that") + ". Remove it.");
    }
    if (has(/^targets:/i)) return q("One of the related records is not a record ID. Remove it.");
    if (has(/out-of-scope-qt/i)) return q("The Bitcoin Core desktop window is outside this review. Ask about the node, wallet signing or the specification.");
    if (has(/out-of-scope-path/i)) {
      const path = (/out-of-scope-path:\s*(\S+)/i.exec(text) || [])[1];
      return q((path ? path + " is" : "This names a file that is") + " not one of the files this review covers. Name a covered file, or remove the related record.");
    }
    if (has(/at most (\d+) characters/i)) return q("This text is too long. Shorten it, or split it into separate questions.");
    if (has(/text required|provide a question/i)) return q("Type a question first.");
    if (has(/one line/i)) return q("Keep the title on one line.");

    const limit = (t) => ({ about: "limit", text: t, id: null });
    if (has(/questions-per-day/i)) return limit("You have sent all your questions for today. The count starts again at 00:00 UTC.");
    if (has(/question-intake-full/i)) return limit("The approval queue is full. Try again in an hour.");
    if (has(/drafts-per-day|draft-daily-budget/i)) return limit("AI wording is used up for today.");
    if (has(/verify-contributor-3-per-day/i)) return limit("You have checked 3 times today. Try again tomorrow.");
    if (has(/ask-tokens-max-active/i)) return limit("You already have 10 tokens. Wait for one to end.");
    if (has(/invite-token-already-redeemed/i)) return limit("This invite was already used. You can still ask without it.");
    if (has(/invite-token-expired/i)) return limit("This invite has expired. Ask the person who sent it for a new one. You can still ask without it.");
    if (has(/invite/i)) return limit("This invite is not valid. You can still ask without it.");

    if (has(/suspended/i)) return { about: "site", text: "This account is suspended here and cannot ask questions.", id: null };
    if (has(/unauthenticated|csrf|origin-mismatch|token-scope|role-required|sign-in-stale/i)) {
      return { about: "session", text: "Sign in again to go on. Your text stays here.", id: null };
    }
    if (has(/github/i)) return { about: "site", text: "GitHub is not answering. Try again in a minute.", id: null };
    return { about: "site", text: "The site is busy. " + waitText(retryAfter), id: null };
  }

  const bytesOf = (text) => (typeof TextEncoder === "function" ? new TextEncoder().encode(text).length : text.length * 3);

  /** How many of the first questions fit one request: at most `max` of them, and at most `bytes` of JSON. */
  function fitOneSend(questions, max, bytes) {
    let size = 0;
    let n = 0;
    for (const question of questions) {
      size += bytesOf(JSON.stringify(question)) + 1;
      if (n >= max || (n > 0 && size > bytes)) break;
      n += 1;
    }
    return n;
  }

  const wordsOf = (text) => new Set(clean(text).toLowerCase().split(/[^\p{L}\p{N}]+/u).filter((w) => w.length > 3));
  /** The record IDs a text names, each once. */
  const recordIds = (text) => [...new Set(String(text || "").match(new RegExp(RECORD_ID_RE, "g")) || [])];

  /**
   * Which AI wording belongs to which note. The model may merge or drop notes, and the reply does not say which, so
   * when fewer come back than went in, each wording goes to the note it shares most words with. A note that got none
   * keeps the person's own words (`draft: null`), in its place.
   */
  function pairDrafts(notes, drafts) {
    if (drafts.length >= notes.length) return drafts.map((draft, i) => ({ note: notes[i] || null, draft }));
    const words = notes.map(wordsOf);
    const given = new Map();
    for (const draft of drafts) {
      const mine = wordsOf(draft.title + " " + draft.question);
      let best = -1;
      let most = -1;
      words.forEach((set, i) => {
        if (given.has(i)) return;
        const shared = [...set].filter((w) => mine.has(w)).length / (set.size || 1);
        if (shared > most) {
          most = shared;
          best = i;
        }
      });
      given.set(best, draft);
    }
    return notes.map((note, i) => ({ note, draft: given.get(i) || null }));
  }

  const DECLINED = {
    "not-sensible": "Too vague to check.",
    duplicate: "Already asked or answered.",
    "off-topic": "Not about SHRINCS or its use in Bitcoin.",
    "redirection-or-unbounded": "Too broad: ask about one rule, file or case.",
    "sensitive-upstream-hold": "It may touch a security problem that is not fixed yet.",
    spam: "Against the rules.",
    abuse: "Against the rules.",
  };

  /**
   * What a sent question's row says. `answers` is the list of record IDs the public log names for its task, or null
   * when nobody has looked. Never claims who works on it or that nothing was found: the API does not say so.
   */
  function statusOf(q, answers, openAtOnce) {
    if (q.state === "pending") return { tag: "Waiting for approval", tone: "pending", text: "Not public.", again: false };
    if (q.state === "held") {
      const why = q.decision_reason === "sensitive-upstream-hold" ? " " + DECLINED["sensitive-upstream-hold"] : "";
      return { tag: "On hold", tone: "pending", text: "Not public. It can still be approved." + why, again: false };
    }
    if (q.state === "declined" || q.state === "rejected") {
      return {
        tag: "Not approved",
        tone: "bad",
        text: "Not public. " + (DECLINED[q.decision_reason] || ""),
        again: q.decision_reason !== "spam" && q.decision_reason !== "abuse",
      };
    }
    if (q.state !== "approved") return { tag: String(q.state || "Sent"), tone: "", text: "", again: false };
    if (answers && answers.length) return { tag: "Finished", tone: "good", text: "", again: false };
    if (q.task_base_state === "done") return { tag: "Finished", tone: "", text: "Public. No written answer is linked.", again: false };
    if (q.task_base_state === "open" && q.task_in_backlog) {
      const n = Number(openAtOnce) || 0;
      return {
        tag: "Waiting its turn",
        tone: "pending",
        text: "Public." + (n ? (n === 1 ? " One of your questions is" : " Up to " + n + " of your questions are") + " open to agents at a time." : ""),
        again: false,
      };
    }
    if (q.task_base_state === "open") return { tag: "Open to agents", tone: "", text: "Public.", again: false };
    return { tag: "Approved", tone: "", text: "Public.", again: false };
  }

  window.shrincsAskText = {
    QUESTION_MAX, TITLE_MAX, WHY_MAX, TARGET_ID_RE,
    clean, cut, splitQuestions, titleOf, plain, recordIds, localProblem, hrefOf, waitText, reasonOf, fitOneSend, pairDrafts, statusOf,
  };
})();
