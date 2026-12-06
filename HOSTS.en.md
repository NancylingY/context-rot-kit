# Host Installation Guide (Exact Paths, Verification & Uninstall)

**English** | [简体中文](./HOSTS.md)

> Paths verified: 2026-12-06 (references at the bottom). Hosts may change discovery paths across upgrades — always confirm with the **Verify** check below.  
> Windows installer supports **Windows PowerShell 5.1+** and **PowerShell 7+**; Unix installer is **Bash 3.2+** compatible.

## DSH (DeepSeek Harness)

- **Project-level**: `<repo>/.dsh/skills/<skill>/SKILL.md` (highest priority) or `<repo>/.agents/skills/<skill>/SKILL.md`
- **User-level**: `~/.dsh/skills/` or `~/.agents/skills/`
- **Priority (community docs)**: project `.dsh/skills` (100) > project `.agents/skills` (200) > custom (300) > user `~/.dsh/skills` (400) > user `~/.agents/skills` (500).
- By default, this kit installs into `~/.agents/skills` (shared with Codex). Pass `-DshNative` / `--dsh-native` to install into DSH's dedicated higher-priority `~/.dsh/skills`.

```powershell
.\install.ps1 -Target dsh             # installs to ~/.agents/skills (shared with Codex)
.\install.ps1 -Target dsh -DshNative  # installs to ~/.dsh/skills (DSH-dedicated)
```

**Verify**: Start a new DSH session and ask "what skills do you have?" — all 5 skills (`context-rot-guard`, etc.) should appear; or say `use context-rot-guard to check this session`.

**Uninstall**: Run `.\install.ps1 -Target dsh -Uninstall` (add `-DshNative` if installed under `~/.dsh/skills`).  
> **Warning**: `~/.agents/skills/` is **shared by both DSH and Codex**. Removing skills there affects both hosts.

**Optional enhancement**: If you want hook-based automatic per-turn injection + stop gates on DSH, you can pair this kit with a native DSH plugin such as `dsh-planning-with-files`.

## Codex (OpenAI)

- **Project-level**: `<repo>/.agents/skills/<skill>/SKILL.md`
- **User-level**: `~/.agents/skills/`
- Codex discovers skills automatically from these directories; `$skill-installer` installs official curated collections.

```powershell
.\install.ps1 -Target codex
```

**Verify**: Restart Codex, type `/skills` or `$` to list skills, or say `run a context-rot checkpoint`.

**Uninstall**: Run `.\install.ps1 -Target codex -Uninstall` (or remove `~/.agents/skills/<skill>`).  
> **Warning**: `~/.agents/skills/` is **shared with DSH**; uninstalling removes the shared copy for both hosts.

## Trae (ByteDance)

- **Project-level**: `<repo>/.trae/skills/<skill>/SKILL.md` (official path)
- **User-level (global)**: `~/.trae/skills/` (`%userprofile%\.trae\skills\` on Windows)
- Some versions also read `.agents/skills/`, but `.trae/skills/` is the official documented path used by this kit.

```powershell
.\install.ps1 -Target trae
```

**Verify**: Restart Trae or refresh the Skills panel to confirm all 5 skills appear, or ask `use session-handoff to write a handoff`.

**Uninstall**: Run `.\install.ps1 -Target trae -Uninstall` (or delete `~/.trae/skills/<skill>`).

## Antigravity (Google)

- **Project-level (workspace)**: `<repo>/.agents/skills/<skill>/SKILL.md`
- **Global**: `~/.gemini/config/skills/<skill>/SKILL.md`
- Antigravity does **not** read `~/.agents/skills` globally (workspace `.agents/skills` is supported).
- Antigravity CLI also reads `~/.gemini/skills/` and `~/.gemini/antigravity-cli/skills/`.

```powershell
.\install.ps1 -Target antigravity
```

**Verify**: Run `/skills` in `agy` (or `/skills reload` if just copied). In App/IDE, restart and check Skills settings.

**Uninstall**: Run `.\install.ps1 -Target antigravity -Uninstall` (or delete `~/.gemini/config/skills/<skill>`).

## WorkBuddy (Tencent, Desktop)

- No documented filesystem install path. Official workflow: **Skills page** → **Add skill / Upload** → select a folder or `.zip` containing `SKILL.md` (with YAML `name` and `description`) → toggle on/off per skill.
- This kit generates clean, identical `dist/workbuddy/*.zip` packages on Windows and macOS/Linux (root-level `SKILL.md` + `references/`, forward-slash `/` paths, no `./` prefix or hidden files).

```powershell
.\install.ps1 -Target workbuddy
```

Upload `dist/workbuddy/context-rot-guard.zip`, etc. You may upload only the self-contained core pair (`context-rot-guard` + `session-handoff`), adding the rest as needed.

**Verify**: Confirm the uploaded skills appear and are enabled on the Skills page, then say `use context-rot-guard to check this long task`.

**Uninstall**: Remove or disable the skills in the WorkBuddy Skills UI (to clean local built zips, run `.\install.ps1 -Target workbuddy -Uninstall`).

## WorkBuddy Code CLI / CodeBuddy (Tencent)

- **Project-level**: `<repo>/.codebuddy/skills/<skill>/SKILL.md`
- **User-level**: `~/.codebuddy/skills/`

```powershell
.\install.ps1 -Target workbuddy-cli
```

**Verify**: Restart the CLI and ask for the skill list, or invoke a skill by name.

**Uninstall**: Run `.\install.ps1 -Target workbuddy-cli -Uninstall` (or remove `~/.codebuddy/skills/<skill>`).

## Repository Hygiene (`.context/` & Git)

When using this kit inside a Git repository, add `.context/` (or at minimum `.context/logs/`) to `.git/info/exclude` or `.gitignore` so temporary state files and large command logs never pollute `git status` or accidental commits.

## Optional Cross-Host Sync Tools

- **`npx skills`**: Supports `codex`, `trae`, `antigravity`, and `codebuddy` (no `dsh` target yet):
  ```bash
  npx skills add NancylingY/context-rot-kit -a codex -a trae -a antigravity -a codebuddy
  ```
- **`agnostic-ai`**: `agnostic-ai sync` can mirror skills across Codex / Trae / Antigravity / CodeBuddy Code (also no DSH target; project `.agents/skills` still works for DSH).

## References

- Trae Skills: <https://docs.trae.ai/ide/skills>
- Antigravity Skills & Discovery: <https://antigravity.google/docs/skills>, <https://antigravity.google/docs/customization-discovery>
- Codex Skills: <https://developers.openai.com/codex/skills>
- WorkBuddy / CodeBuddy Skills: <https://www.codebuddy.cn/docs/cli/skills>, <https://www.codebuddy.cn/docs/cli/codebuddy-dir>
- `npx skills` supported agents: <https://github.com/vercel-labs/skills/blob/main/docs/agents.md>
- DSH skill paths & priority (community): <https://github.com/TimeMachineLab/awesome-deepseek-harness-zh/blob/main/docs/skills.md>
