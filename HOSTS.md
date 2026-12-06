# 各宿主安装说明（精确路径 + 验证 + 卸载）

[English](./HOSTS.en.md) | **简体中文**

> 路径核对时间：2026-12-06。来源见文末。宿主升级可能改路径，装完按“验证”一节确认。  
> Windows 脚本支持 **Windows PowerShell 5.1+** 与 **PowerShell 7+**；macOS/Linux 脚本兼容 **Bash 3.2+**。

## DSH（DeepSeek Harness）

- **项目级**：`<repo>/.dsh/skills/<skill>/SKILL.md`（优先级最高）或 `<repo>/.agents/skills/<skill>/SKILL.md`
- **用户级**：`~/.dsh/skills/` 或 `~/.agents/skills/`
- 优先级（社区文档）：项目 `.dsh/skills` 100 > 项目 `.agents/skills` 200 > 自定义目录 300 > 用户 `~/.dsh/skills` 400 > 用户 `~/.agents/skills` 500。
- 本包默认装 `~/.agents/skills`，与 Codex 共用；若想让 DSH 独占并优先命中，加 `-DshNative` / `--dsh-native` 装至 `~/.dsh/skills`。

```powershell
.\install.ps1 -Target dsh             # 装到 ~/.agents/skills（与 Codex 共用）
.\install.ps1 -Target dsh -DshNative  # 装到 ~/.dsh/skills（DSH 专属高优先级）
```

**验证**：新开一个 DSH 会话，问“你有哪些可用 skills？”应能看到 `context-rot-guard` 等五个；或直接说“用 context-rot-guard 检查当前会话”。

**卸载**：执行 `.\install.ps1 -Target dsh -Uninstall`（若装在 `~/.dsh/skills` 需加 `-DshNative`）。  
> **注意**：`~/.agents/skills/` 由 **DSH 与 Codex 共用**，删除该目录下的技能会同时影响两个宿主。

**增强选项**：DSH 支持插件（可做每轮重注入的 hooks）。若需要“自动每轮注入 + Stop gate”，可另装 `dsh-planning-with-files` 插件，与本包不冲突。

## Codex（OpenAI）

- **项目级**：`<repo>/.agents/skills/<skill>/SKILL.md`
- **用户级**：`~/.agents/skills/`
- Codex 也支持从技能目录自动发现；`$skill-installer` 用于装官方精选集。

```powershell
.\install.ps1 -Target codex
```

**验证**：重启 Codex；输入 `/skills` 或 `$` 查看可用技能；或说 `run a context-rot checkpoint`。

**卸载**：执行 `.\install.ps1 -Target codex -Uninstall`（或手动删除 `~/.agents/skills/<skill>`）。  
> **注意**：`~/.agents/skills/` 与 **DSH 共用**，卸载会同步移除 DSH 共享副本。

## Trae（ByteDance）

- **项目级**：`<repo>/.trae/skills/<skill>/SKILL.md`（官方路径）
- **用户级（全局）**：`~/.trae/skills/`；Windows 为 `%userprofile%\.trae\skills\`
- 部分文档/版本也识别 `.agents/skills/`，但官方文档给的是 `.trae/skills/`，本包按官方路径安装。
- 技能在对话中按需触发，也可在 Skills 面板查看/开关。

```powershell
.\install.ps1 -Target trae
```

**验证**：重启 Trae 或刷新 Skills 面板；应看到五个技能。对话里说“用 session-handoff 写交接”。

**卸载**：执行 `.\install.ps1 -Target trae -Uninstall`（或删除 `~/.trae/skills/<skill>`）。

## Antigravity（Google）

- **项目级（workspace）**：`<repo>/.agents/skills/<skill>/SKILL.md`
- **全局**：`~/.gemini/config/skills/<skill>/SKILL.md`
- Antigravity **不读取** `~/.agents/skills` 作为全局技能目录（项目内 `.agents/skills` 可以）。
- Antigravity CLI 额外读取 `~/.gemini/skills/` 与 `~/.gemini/antigravity-cli/skills/`。
- 插件形式：`~/.gemini/config/plugins/<plugin>/skills/`，用 `agy plugin install <owner>/<repo>` 安装。

```powershell
.\install.ps1 -Target antigravity
```

**验证**：`agy` 中执行 `/skills`；若刚复制完没显示，执行 `/skills reload`。App/IDE 端重启后查看 Skills 设置。

**卸载**：执行 `.\install.ps1 -Target antigravity -Uninstall`（或删除 `~/.gemini/config/skills/<skill>`）。

## WorkBuddy（腾讯，桌面版）

- 无公开的目录安装路径。官方用法：**Skills 页面** → Add skill / Upload → 选择**包含 `SKILL.md` 的文件夹或 `.zip`**（YAML 里需有 `name` 和 `description`）→ 安装后按对话自然语言调用，可单独开关。
- 本包生成的 `dist/workbuddy/*.zip` 在 Windows 与 macOS/Linux 下均为统一干净根目录结构（`SKILL.md` + `references/`，使用 `/` 分隔符、无 `./` 前缀与隐藏文件）。

```powershell
.\install.ps1 -Target workbuddy
```

然后：打开 WorkBuddy → Skills（技能）→ 上传 `dist/workbuddy/context-rot-guard.zip` 等。可只上传 `context-rot-guard` 和 `session-handoff` 两个核心（已完全自包含），其余按需。

**验证**：Skills 页出现已上传技能并开启；对话里说“用 context-rot-guard 检查这个长任务”。

**卸载**：在 Skills 页对应技能上移除/关闭（如需清理本地构建包可运行 `.\install.ps1 -Target workbuddy -Uninstall`）。

## WorkBuddy Code CLI / CodeBuddy（腾讯）

- **项目级**：`<repo>/.codebuddy/skills/<skill>/SKILL.md`
- **用户级**：`~/.codebuddy/skills/`
- 插件也可携带技能；本包是纯技能目录，不用插件。

```powershell
.\install.ps1 -Target workbuddy-cli
```

**验证**：重启 CLI 后请求技能列表，或直接以自然语言点名。

**卸载**：执行 `.\install.ps1 -Target workbuddy-cli -Uninstall`（或删除 `~/.codebuddy/skills/<skill>`）。

## 仓库卫生提醒（`.context/` 与 Git）

在 Git 仓库中使用本技能包时，建议将 `.context/`（或至少 `.context/logs/`）加入本地 `.git/info/exclude` 或项目 `.gitignore`，避免临时状态文件与大命令日志污染 `git status` 或误入提交。

## 跨宿主同步（可选）

- **`npx skills`**：支持 `codex`、`trae`、`antigravity`、`codebuddy` 四个目标（无 DSH）。把本包推到 Git 后：
  ```bash
  npx skills add NancylingY/context-rot-kit -a codex -a trae -a antigravity -a codebuddy
  ```
- **agnostic-ai**：`agnostic-ai sync` 可从一份源生成 Codex / Trae / Antigravity / CodeBuddy Code 等目标；同样没有 DSH 目标（项目仍可通过 `.agents/skills` 被 DSH 读到）。星标少（约 32），先在小项目验证。

## 来源

- Trae 技能目录：<https://docs.trae.ai/ide/skills>
- Antigravity 技能与发现路径：<https://antigravity.google/docs/skills>、<https://antigravity.google/docs/customization-discovery>、<https://antigravity.google/docs/migration/workflows-to-skills/>
- Codex 技能：<https://developers.openai.com/codex/skills>
- WorkBuddy / CodeBuddy 技能：<https://www.codebuddy.cn/docs/cli/skills>、<https://www.codebuddy.cn/docs/cli/codebuddy-dir>
- `npx skills` 支持列表：<https://github.com/vercel-labs/skills/blob/main/docs/agents.md>
- DSH 技能目录与优先级（社区整理）：<https://github.com/TimeMachineLab/awesome-deepseek-harness-zh/blob/main/docs/skills.md>
