# Plan file templates

> **Single Source of Truth**: Goal, `Hard Constraints [IMMUTABLE]` (`C1, C2...`), and `Decisions` live uniquely in `.context/STATE.md` (create `.context/STATE.md` if missing). Do **not** duplicate them in `.context/task_plan.md`.

## `.context/task_plan.md` (≤120 lines)

```markdown
# Task plan — <name>

Authority: `.context/STATE.md` (Goal, Hard Constraints `C#`, Decisions)
Verification gates:
- `<command>` → expected: <result>

## Phases

### Phase 1 — <name>  [status: in_progress]
- [ ] <bounded step>
- [ ] <bounded step>
- Verify: `<command>`

### Phase 2 — <name>  [status: not_started]
- [ ] <bounded step>
- Verify: `<command>`

## Out of scope
- <item> — reason: <why excluded>
```

Status values: `not_started`, `in_progress`, `blocked`, `done`. Exactly one phase may be `in_progress`.

## `.context/findings.md` (≤120 lines, append-only with archive rotation)

One entry per verified in-scope discovery (exclude unrelated chatter/noise; decisions belong in `.context/STATE.md`):

```markdown
Archive: <none or .context/archive/findings-001.md>

## <YYYY-MM-DD> — <short title>
- Fact: <verified truth>
- Evidence: <command / file:line / link>
- Consequence: <impact on execution>
```

## `.context/progress.md` (≤120 lines, chronological with archive rotation)

One line per step:

```markdown
Archive: <none or .context/archive/progress-001.md>

- <YYYY-MM-DD HH:MM> <step> — result: <ok/failed/blocked> — verification: <command + exit/output summary>
```

## Housekeeping & Rotation

- **Never rewrite history in place**: when `.context/findings.md` or `.context/progress.md` exceeds ~120 lines, move older resolved entries intact into `.context/archive/<file>-NNN.md` and update the top `Archive:` pointer.
- **Compression floor**: never drop failed attempt signatures (needed to avoid retries), exact file paths, or verification evidence.
- **Hygiene**: never store secrets, full raw logs, or generated code here; keep `.context/logs/` out of Git via `.git/info/exclude` or `.gitignore`.
