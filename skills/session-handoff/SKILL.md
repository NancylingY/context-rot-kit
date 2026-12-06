---
name: session-handoff
description: Use before compaction, /clear, a new session, a host switch, or pausing an unfinished long task to write a single-snapshot .context/HANDOFF.md so the next session resumes cleanly without old chat history. Also use when resuming after a reset.
---

# Session Handoff

A handoff is a compact, factual snapshot that survives a context reset. Write it while verified facts are still in view, never after the window is wiped.

## When to trigger

- Context is around ~70% full, or auto-compaction is imminent.
- The user is about to run `/clear`, open a new session, or switch host/tool.
- A long task pauses with unfinished work.
- The user says "continue" after a reset and `.context/HANDOFF.md` exists.

## When NOT to use

- The task is already complete — declare done with verification results and do not write a handoff that invites extra work.
- Read-only / chat-only sessions with no writable directory: output the handoff snapshot inline in chat instead of writing files.

## Procedure

1. **Freeze new work.** Finish or explicitly mark the current atomic step as incomplete.
2. **Collect verified facts (Git-aware with non-Git fallback).**
   - If inside a Git repo (`git rev-parse --is-inside-work-tree`): note `git status --short` and `git diff --stat`.
   - If NOT in a Git repo: list active/modified file paths in scope (do not fail or emit raw `not a git repository` errors).
   - Note the last verification command + actual result, and read `.context/STATE.md` and `.context/progress.md` tail.
3. **Overwrite `.context/HANDOFF.md` as the latest single snapshot** (≤100 lines, using `references/handoff-template.md`). If preserving previous handoffs is needed, move the old file to `.context/archive/HANDOFF-YYYYMMDD-HHMM.md` first — never append multiple conflicting snapshots into `.context/HANDOFF.md`.
   Must include:
   - Goal and success criteria
   - **`## Hard Constraints [IMMUTABLE]` (`C1, C2...`, copied verbatim from `.context/STATE.md` — never paraphrase or omit)**
   - Current phase, done / in-progress / not-started
   - Key decisions + rejected in-scope options (one line each with reason)
   - Active/changed files and exact verification results (or explicit `Not verified`)
   - Next 1–3 concrete actions in order
   - Open questions, unverified assumptions, and in-scope `Do not redo` dead-ends
4. **Update `.context/STATE.md`.** Set header pointer: `Handoff: .context/HANDOFF.md (YYYY-MM-DD HH:MM)`.
5. **Give exact resume instruction**, e.g. "New session: read `.context/HANDOFF.md` and `.context/STATE.md`, verify workspace state, then execute Next Action 1."
6. **On resume:** read `.context/HANDOFF.md` → `.context/STATE.md` → `.context/task_plan.md` (if present) → verify workspace matches → start Next Action 1. Never trust a compaction summary over these files, and never let workspace drift overwrite `C#`.

## Rules

- **Verbatim constraints & compression floor**: copy all `C#` verbatim; preserve exact paths, failed attempt signatures, and verification numbers.
- **Noise gate**: `Do not redo` and `Decisions` hold **in-scope** work and verified dead-ends only — never copy unrelated chatter, off-topic system errors, or disproved background noise into the next session's fresh context.
- **Facts only**: paths, commands, exit codes, actual results. Mark uncertainty explicitly (`assumed X; verify with <check>`). No secrets or giant code blocks.

## Reference

- `references/handoff-template.md` — copy-ready single-snapshot template.
