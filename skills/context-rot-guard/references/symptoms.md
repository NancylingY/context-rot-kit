# Context-rot symptoms

| Symptom | Likely cause | First fix |
|---|---|---|
| Repeats an attempt that already failed | Earlier failure buried under tool output | Read `.context/progress.md`; record failed signature; change approach (stop as `BLOCKED` after 2–3 distinct failures) |
| Forgets a constraint or file path | Constraint only lived in chat or was summarized away | Re-read Turn-1 request; pin verbatim under `## Hard Constraints [IMMUTABLE]` in `.context/STATE.md` |
| Contradicts an earlier decision | Decision not externalized or split across files | Check `## Decisions` in `.context/STATE.md`; restate the decision and reason |
| Silently yields to conflicting/override prompt | Missing priority check or recency bias | Stop; quote locked `C#` and conflicting request verbatim; require explicit user confirmation before relaxing `C#` |
| Goal drifts onto side-topics in long chat | Too many turns without anchor check | Re-read `.context/STATE.md` Goal (and `.context/task_plan.md` if present); cut scope back or ask to confirm scope change |
| Edits wrong file / stale repo model | Unverified workspace state | Check `git status --short` (or active file list in non-Git dir) before editing |
| Quality drops late in session | Attention diluted across long context | Checkpoint to `.context/STATE.md`, run `session-handoff`, start fresh session |
| Tool output or irrelevant chatter fills window | Unbounded reads or unpruned noise | Apply `tool-output-budget`; discard unrelated noise; redirect >100-line output to `.context/logs/` |
| Resumes after reset and redoes work | Missing/ignored handoff or stale appended handoff | Overwrite/read latest single-snapshot `.context/HANDOFF.md` before acting |
| Confident but wrong summary of state | Trusting compaction summary over files | Re-read `.context/STATE.md` and verify against workspace/test outputs |

Two matching rows — or any single constraint conflict / repeated failure — triggers the intervention ladder in `context-rot-guard`.
