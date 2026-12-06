# Checkpoint and resume protocol

## Checkpoint (before compaction, reset, or when rot/drift is detected)

1. **Freeze**: stop starting new work. Note the current atomic step.
2. **Verify reality (Git-aware with non-Git fallback)**:
   - If inside a Git repo (`git rev-parse --is-inside-work-tree`): run `git status --short` and the smallest relevant test/check.
   - If NOT in a Git repo: list modified/created files in scope and record the latest check/test result (do not fail on missing `.git`).
3. **Update `.context/STATE.md`** (≤100 lines, see `references/state-template.md`):
   - Goal and finish line (one line)
   - `## Hard Constraints [IMMUTABLE]` (`C1, C2...`, verbatim — never summarize away)
   - Current phase pointer and single concrete Next action
   - Decisions with dates and reasons (unique authority for decisions)
   - Open questions / unverified assumptions and Active files
   - Exclude unrelated chatter, off-topic errors, and secrets
4. **Log progress**: append step, result, and verification to `.context/progress.md` (rotate older entries to `.context/archive/progress-NNN.md` if >120 lines).
5. **Handoff** if context is ~70% full or a reset is coming: run `session-handoff` (or write `.context/HANDOFF.md` with verbatim `C#`).
6. **Tell the user**: what was written, where, and the exact next step to resume.

## Resume (new or compacted session)

1. Read `.context/HANDOFF.md` (if present), then `.context/STATE.md`, then `.context/task_plan.md` head (if present).
2. Verify workspace state: `git status --short` and `git diff --stat` (if Git repo), or inspect active files listed in `.context/STATE.md` (if non-Git).
3. **Reconcile reality vs. state carefully**:
   - For **progress & file state**: trust verified workspace reality and update `.context/STATE.md` / `.context/progress.md` with a dated note.
   - For **Goal & Hard Constraints (`C#`)**: NEVER let buggy code or drift overwrite `C#`. If current files violate a locked `C#`, log it as a regression/defect to fix.
4. Continue at the first uncompleted "Next action". Do not re-plan from scratch.
5. If `.context/HANDOFF.md` is missing or stale, say so; reconstruct progress from workspace + `.context/STATE.md`, then write a fresh checkpoint before continuing.

## What not to do

- Do not compact or clear with uncommitted decisions living only in chat.
- Do not resume by asking the model to "remember" — read `.context/STATE.md` / `.context/HANDOFF.md`.
- Do not edit or rewrite past entries in `.context/findings.md` in place; append corrections or rotate older blocks intact to `.context/archive/`.
- Do not treat a compaction summary or pasted short summary as authoritative over `.context/STATE.md` Hard Constraints.
- Do not let checkpoint reads/writes trigger another checkpoint immediately (observe ≥3 substantive work steps between routine checks).
