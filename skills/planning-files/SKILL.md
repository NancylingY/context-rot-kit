---
name: planning-files
description: Use when a task takes more than three steps, spans multiple sessions, or risks losing its plan after compaction. Maintains disk-based plan, findings, and progress files anchored to .context/STATE.md so the agent resumes from disk instead of memory.
---

# Planning Files

In-context todo lists vanish after compaction or `/clear`. This skill keeps execution phases, discoveries, and progress on disk and re-reads the active pointer every working turn.

## When to use

- The task has >3 steps, touches multiple files, or has an unclear finish line.
- Work may span sessions, compactions, or hosts.
- You detect goal drift or repeated attempts, or `.context/` files already exist (resume instead of restarting).

## When NOT to use

- Simple single-turn Q&A or ≤3-step edits where file overhead exceeds task effort.
- Read-only or no-write directories: never create `.context/`; keep a compact inline checklist in chat instead.

## File layout (single source of truth)

Create `.context/` at the project root (on first creation in a Git repo, advise adding `.context/` — or at minimum `.context/logs/` — to `.git/info/exclude` or `.gitignore`):

- `.context/STATE.md` (≤100 lines) — **unique owner** of Goal, verbatim `Hard Constraints [IMMUTABLE]` (`C1, C2...`), Decisions, and Current Pointer (create if missing; do NOT duplicate Goal/Constraints in `task_plan.md`).
- `.context/task_plan.md` (≤120 lines) — Phases with checkboxes, verification commands, and Out of scope; references `.context/STATE.md`.
- `.context/findings.md` (≤120 lines) — append-only verified facts, gotchas, commands that worked, and test evidence (decisions belong in `.context/STATE.md`).
- `.context/progress.md` (≤120 lines) — chronological log of steps, results, and verification outputs.

Use `references/templates.md` for exact shapes.

## Working loop

1. **Turn start:** read `.context/STATE.md` head (Goal + locked `C#` + pointer), `.context/task_plan.md` active phase, and the tail of `.context/progress.md`.
2. **Do one bounded step.** One file, one command, or one verification.
3. **Record:** check off the step in `.context/task_plan.md`, append result + verification to `.context/progress.md`, and append verified surprises to `.context/findings.md`.
4. **Reconcile before continuing.** Workspace reality updates progress/files only; never silently relax Goal or `C#`.
5. **Compact-safe:** before heavy operations or compaction risk, ensure `.context/STATE.md` and `.context/task_plan.md` reflect current state.

## Completion gate

Only declare done when all hold:
- Every required phase in `.context/task_plan.md` is checked, or remaining items are explicitly marked out of scope.
- Every locked Hard Constraint (`C#`) in `.context/STATE.md` is verified verbatim.
- Verification commands and actual outputs are recorded in `.context/progress.md`.
- `.context/findings.md` has no unresolved contradiction and no unverified blocking assumption remains.

If any gate fails, report the exact remaining gap instead of claiming success.

## Rules

- Exactly one phase `in_progress` at a time.
- **No silent scope or constraint changes**: modifying a locked `C#` requires explicit user confirmation first (logged with date + reason in `.context/STATE.md`).
- **Append-only + Archive rotation**: never edit or rewrite past entries in `.context/findings.md` or `.context/progress.md` in place. When a file exceeds ~120 lines, move older resolved blocks intact to `.context/archive/<name>-NNN.md` and keep a 1-line archive pointer + active entries.
- **Compression floor**: never drop verbatim `C#`, exact paths, failed attempt signatures, or verification results.
- Never store secrets, raw full logs, unrelated chatter, or generated code in `.context/` files.

## Reference

- `references/templates.md` — templates for `.context/task_plan.md`, `.context/findings.md`, and `.context/progress.md`.
