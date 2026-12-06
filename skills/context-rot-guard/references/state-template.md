# STATE.md template

Copy this into `.context/STATE.md` and keep it under ~100 lines. This file is the **single authoritative source** for Goal, Hard Constraints, Decisions, and Current Pointer (do not duplicate Goal/Constraints in `.context/task_plan.md`).

```markdown
# State — <task name>

Updated: <YYYY-MM-DD HH:MM>  |  Handoff: <none or .context/HANDOFF.md (YYYY-MM-DD HH:MM)>

## Goal
<one sentence: concrete deliverable and finish line>

## Hard Constraints [IMMUTABLE — never summarize or silently overwrite]
- [C1] <exact verbatim hard constraint>
- [C2] <exact verbatim hard constraint>

## Soft Preferences [REVERSIBLE]
- <style / approach preference>

## Current Pointer
- Phase: <n> / <total> — <phase name> (`in_progress`)
- Plan: <.context/task_plan.md or inline>
- Next action: <single concrete file/command step>

## Decisions (date — decision — reason)
- <YYYY-MM-DD> — <decision> — <why>
- <YYYY-MM-DD> — Rejected: <option> — <why (in-scope dead-ends only; no unrelated chatter)>

## Open Questions / Unverified Assumptions
- <item> — <how to verify or who must confirm>

## Active Files
- `<relative/path>` — <role>
```

## Rules

- **Hard Constraints (`C#`)** are exempt from summarization/pruning. Only modify a `C#` after explicit user confirmation of that ID, and append a dated record under `## Decisions`.
- **No noise pollution**: never paste unrelated logs, off-topic chat, or disproved background rumors here.
- **No secrets**: never store tokens, keys, credentials, or raw PII.
- **Diskless fallback**: if the workspace is read-only or chat-only, emit a compact 4-line inline anchor (`Goal | Locked C# | Phase | Next`) at checkpoints instead of creating `.context/STATE.md`.
