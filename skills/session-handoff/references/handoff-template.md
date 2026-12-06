# HANDOFF.md template

Overwrite `.context/HANDOFF.md` with this single-snapshot template (≤100 lines). If a previous handoff should be kept for history, move it to `.context/archive/HANDOFF-YYYYMMDD-HHMM.md` before writing.

```markdown
# Handoff — <task name>

Written: <YYYY-MM-DD HH:MM>  |  Session: <host / session id if known>
Repo/Workspace: <relative or root path>  |  VCS: <branch@short-sha or non-Git>

## Goal
<one sentence>

## Hard Constraints [IMMUTABLE — copy verbatim from .context/STATE.md]
- [C1] <exact verbatim hard constraint>
- [C2] <exact verbatim hard constraint>

## Success criteria
- [ ] <criterion 1>
- [ ] <criterion 2>

## Current state
- Phase: <n> / <total> — <name>
- Done: <verified completed items>
- In progress: <item, exact remaining delta>
- Not started: <items>

## Decisions (date — decision — reason)
- <YYYY-MM-DD> — <decision> — <why>
- Rejected (in-scope only): <option> — <why>

## Files
- Changed: `<path>` — <what changed>
- Created: `<path>`
- Read first: `.context/HANDOFF.md`, `.context/STATE.md`

## Verification
- `<command>` → <actual exit code / result>
- Not verified: <what, why>

## Next actions (in order)
1. <concrete action with exact file/command>
2. <concrete action>
3. <concrete action>

## Do not redo (in-scope completed work & verified dead-ends only)
- <already done step or failed attempt signature + why it failed>

## Open questions / Unverified assumptions / Risks
- Assumed: <assumption> — verify with: <check>
- Risk: <risk> — mitigation: <action>
```

## Rules

- **Single authoritative snapshot**: always overwrite `.context/HANDOFF.md` (archive older versions to `.context/archive/` if needed) so `Next actions` is never ambiguous.
- **Zero constraint loss**: never omit, paraphrase, or merge `Hard Constraints [IMMUTABLE]`.
- **Zero noise carry-over**: exclude unrelated chatter, off-topic errors, and disproved rumors.
- **No secrets**: never include tokens, credentials, keys, or raw PII.
