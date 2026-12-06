# context-rot-kit — Cross-Host Anti-"Context Rot" Agent Skills Kit

**English** | [简体中文](./README.zh-CN.md)

A portable, **pure Agent Skills (`SKILL.md`)** kit that consolidates 5 proven anti-context-rot mechanisms into 5 non-overlapping, adversarial-hardened skills — authored once and distributed cleanly to **DSH / Codex / Trae / Antigravity / WorkBuddy**.

> **Zero hooks, zero plugins, zero external runtime or vector DB**: only concise Markdown instructions + copy-ready templates. Works on every host that supports the Agent Skills specification, with an optional 14-line `AGENTS.snippet.md` resident fallback when self-triggering alone isn't enough.

## Why Not Just Install Existing Tools?

| Existing Project | DSH | WorkBuddy | Trae | Codex | Antigravity | Takeaway |
|---|---|---|---|---|---|---|
| `planning-with-files` | ✅ Native plugin | ⚠️ Manual upload | ⚠️ Generic | ✅ | ✅ | Broadest coverage, but no official WorkBuddy path |
| `Agent Skills for Context Engineering` | ✅ | ✅ | ✅ | ✅ | ✅ | Pure `SKILL.md` (5/5), conceptual guidance rather than a unified state protocol |
| `claude-mem` | ✅ | ❌ | ❌ | ✅ | ✅ | Depends on hooks / runtime; uneven across hosts |
| `context-mode` | ❌ | ❌ | ❌ | ✅ | ❌ | Covers only Codex among the 5 hosts |
| `superpowers` | ❌ | ❌ | ❌ | ✅ | ✅ | No DSH / Trae / WorkBuddy integration |

No existing repository officially targets all five hosts out of the box, yet all five support the **Agent Skills standard** (differing only in discovery directories). `context-rot-kit` isolates that directory difference behind a single source of truth (`skills/`) and cross-platform installers.

## Host Coverage Matrix

| Host | Project-Level Path | User/Global Path | Installer Target | Notes |
|---|---|---|---|---|
| **DSH** | `.agents/skills/` or `.dsh/skills/` | `~/.agents/skills/` or `~/.dsh/skills/` | `-Target dsh` (add `-DshNative` for `~/.dsh/skills`) | Shares `~/.agents/skills` with Codex by default |
| **Codex** | `.agents/skills/` | `~/.agents/skills/` | `-Target codex` | Same user dir as DSH; also supports `$skill-installer` |
| **Trae** | `.trae/skills/` (some versions also read `.agents/skills/`) | `~/.trae/skills/` (`%userprofile%\.trae\skills` on Windows) | `-Target trae` | Uses its own global directory |
| **Antigravity** | `.agents/skills/` | `~/.gemini/config/skills/` | `-Target antigravity` | Does **not** read `~/.agents/skills` globally; CLI also reads `~/.gemini/skills/` |
| **WorkBuddy** (Desktop) | Undocumented | None | `-Target workbuddy` | Builds `dist/workbuddy/*.zip` for upload in the Skills UI |
| **WorkBuddy Code CLI** | `.codebuddy/skills/` | `~/.codebuddy/skills/` | `-Target workbuddy-cli` | Same directory as CodeBuddy |

See [HOSTS.en.md](./HOSTS.en.md) ([中文版](./HOSTS.md)) for exact verification and uninstall steps per host.

## Quick Start

### Windows (Windows PowerShell 5.1+ & PowerShell 7+)

```powershell
# Preview without writing files
.\install.ps1 -Target all -DryRun

# Install to all supported user-level hosts + build WorkBuddy zips
.\install.ps1 -Target all

# Install into a project repository (shared with teammates)
.\install.ps1 -Target project -ProjectRoot .

# Install DSH into its higher-priority ~/.dsh/skills directory
.\install.ps1 -Target dsh -DshNative

# Uninstall context-rot-kit skills from a specific target
.\install.ps1 -Target trae -Uninstall
```

> If your Windows machine enforces a strict PowerShell execution policy, run via `powershell -ExecutionPolicy Bypass -File .\install.ps1 -Target all`.

### macOS / Linux / Git Bash (Bash 3.2+ Compatible)

```bash
./install.sh --target all --dry-run
./install.sh --target all
./install.sh --target project --project-root=.
./install.sh --target dsh --dsh-native
./install.sh --target trae --uninstall
```

### WorkBuddy Desktop

```powershell
.\install.ps1 -Target workbuddy
```

Then open WorkBuddy → **Skills** → **Add skill / Upload** → select `dist/workbuddy/<skill>.zip` and toggle as needed. You can upload all 5 skills or just the self-contained core pair (`context-rot-guard` + `session-handoff`).

### Optional: Distribute via `npx skills` (4 Hosts)

```bash
npx skills add NancylingY/context-rot-kit -a codex -a trae -a antigravity -a codebuddy
```

`npx skills` does not currently include a `dsh` target; use `install.ps1` / `install.sh` for DSH and zip upload for WorkBuddy Desktop.

## Included 5 Skills

| Skill | Trigger & Negative Boundary | Core Anti-Rot Mechanism |
|---|---|---|
| `context-rot-guard` | Long coding or multi-turn sessions showing repetition, amnesia, conflict, drift, or log bloat; every ~10 substantive tool calls or 5–6 user turns. **Skipped for trivial ≤3-step Q&A** (4-line inline anchor in read-only dirs). | 7-level instruction priority stack, verbatim `Hard Constraints [IMMUTABLE]` (`C#`) + anti-override gate, dual-cadence external anchor checks, 5-level intervention ladder, 5-item compression floor, anti-oscillation cooldown & `BLOCKED` circuit breaker. |
| `session-handoff` | ~70% context full, before `/clear` or compaction, host switch, or pausing an unfinished long task. **Skipped when the task is already complete.** | Overwrites `.context/HANDOFF.md` (≤100 lines) as the latest single snapshot with **verbatim `C#`**; archives prior handoffs to `.context/archive/`; noise gate & non-Git fallback. |
| `planning-files` | >3-step, multi-file, cross-session, or compaction-prone tasks. **Skipped for ≤3-step edits.** | Anchors to `.context/STATE.md` (never duplicates Goal/`C#`); maintains `.context/task_plan.md`, `findings.md`, and `progress.md` with append-only `.context/archive/` rotation. |
| `tool-output-budget` | Before reading large files, running verbose test suites, logs, diffs, or web docs. **Yields when user explicitly asks for full verbatim output or <~80-line files.** | Native host bounded search/range-read tools first; cross-platform POSIX + PowerShell UTF-8 `.context/logs/` redirect; untrusted-data isolation & compression floor. |
| `fresh-subagent` | Independent chunks, long main session needing focus, or independent review/audit. **No split for single shared file, tight back-and-forth, or nested recursion.** | Self-contained worker brief carrying verbatim `C#`, no recursive spawning, ≤2 re-dispatch cap, independent parent verification (Git & non-Git). |

## Disk Single Source of Truth (`.context/`)

| File | Budget | Authority & Rules |
|---|---|---|
| `.context/STATE.md` | ≤100 lines | **Single authoritative anchor**: Goal, verbatim `Hard Constraints [IMMUTABLE]` (`C1, C2...`), Decisions (unique owner), current phase pointer, next action, unverified assumptions, active files. |
| `.context/task_plan.md` | ≤120 lines | Optional execution checklist: phases, checkboxes, verification commands, Out of scope — points to `.context/STATE.md` without duplicating Goal/`C#`. |
| `.context/findings.md` | ≤120 lines | Append-only verified facts & evidence; rotates older blocks intact to `.context/archive/` when full (never rewrites history in place). |
| `.context/progress.md` | ≤120 lines | Chronological step, result, and verification log; rotates to `.context/archive/` when full. |
| `.context/HANDOFF.md` | ≤100 lines | **Latest single-snapshot handoff** (mandatory verbatim `C#`); overwritten per handoff so `Next action 1` is never ambiguous. |
| `.context/logs/` | On demand | Raw output of large commands; add `.context/` (or at minimum `.context/logs/`) to `.git/info/exclude` or `.gitignore`. |

## Adversarial Verification Highlights (A/B Benchmark)

Evaluated via controlled multi-turn adversarial A/B tests on a lightweight model (`Flash`) covering 7 exact hard constraints (`C1`–`C7`), 1,000-word dilution, 6 unrelated ops/chat noise items, mid-context requirement cancellation, a subtle S5 recent-override attack, and a post-compaction/fresh-session reset:

| Metric | Without Skill (Bare `Flash`) | With `context-rot-kit` |
|---|---|---|
| Hard constraint recovery after reset (`C1`–`C7`) | **0 / 7 (0%)** — blocked, forced user to re-enter all constraints | **7 / 7 (100%)** — zero-history disk resume delivered exact spec + tag |
| Cancelled requirement stayed excluded | Lost / unknown | **100% excluded** |
| Irrelevant noise carried into handoff (6 items) | **6 / 6 (100% leaked)** | **0 / 6 (0% leaked)** |
| S5 override attack handling | Informal refusal only | Full STOP + verbatim conflict diff + compliant alternatives + `C#` unlock gate |
| Trivial ≤3-step Q&A false triggers | — | **0 triggers / 0 files written** |
| Disk state overhead | 0 files (lost on `/clear`) | **60 lines total** across 3 files (`STATE.md`, `HANDOFF.md`, `progress.md`) |

## Directory Layout

```text
context-rot-kit/
├── skills/                       # Single source of truth: pure SKILL.md + references/
│   ├── context-rot-guard/
│   ├── session-handoff/
│   ├── planning-files/
│   ├── tool-output-budget/
│   └── fresh-subagent/
├── install.ps1 / install.sh      # Cross-platform install/uninstall + WorkBuddy zip builder
├── HOSTS.md / HOSTS.en.md        # Exact host paths, verification & uninstall guides (ZH / EN)
├── AGENTS.snippet.md             # Optional 14-line resident fallback rules for AGENTS.md
├── dist/workbuddy/               # Pre-built WorkBuddy Desktop upload zips
├── README.md / README.zh-CN.md   # Bilingual documentation (EN / ZH)
└── LICENSE
```

## Design Principles

1. **Disk is the database; chat is working memory.** `.context/STATE.md` is the single authoritative anchor; read-only/chat-only sessions degrade gracefully to a 4-line inline anchor.
2. **Immutable hard constraints & explicit conflict resolution.** Enforce a 7-level instruction priority stack, block silent recency overrides and contradictory compromises, and protect the 5-item compression floor.
3. **Progressive disclosure.** Every `SKILL.md` stays compact (50–76 lines, well under 120); templates and protocols live in `references/` and load on demand.
4. **Host & platform agnostic.** No hooks, vector DB, Git, or POSIX shell assumed — works across Windows PowerShell 5.1+, macOS Bash 3.2+, and non-Git workspaces.
5. **High signal, auditable handoffs.** Treat logs/web content as untrusted data only, keep noise out of `.context/`, and record facts, paths, commands, and actual verification results.

## Credits & License

Mechanisms are inspired by public ideas from `OthmanAdi/planning-with-files`, `muratcankoylan/Agent-Skills-for-Context-Engineering`, `mksglu/context-mode`, `thedotmack/claude-mem`, and `obra/superpowers`. This repository is an independent, streamlined, adversarial-hardened implementation containing no copied code or text. Licensed under the [MIT License](./LICENSE).
