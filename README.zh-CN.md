# context-rot-kit — 跨宿主抗「上下文腐烂」Agent 技能包

[English](./README.md) | **简体中文**

一套 **纯 Agent Skills（`SKILL.md`）** 的可移植技能包：将 5 种已被验证的抗 context-rot 机制整合成 5 个职责清晰、互不冲突且经过对抗加固的技能，一次编写、分发到 **DSH / Codex / Trae / Antigravity / WorkBuddy**。

> **零 hooks、零插件、零外部运行时与向量数据库**：仅由精简 Markdown 指令 + 模板组成。任何支持 Agent Skills 规范的宿主都可直接使用；无 hooks 宿主可叠加 14 行的 `AGENTS.snippet.md` 作为常驻兜底。

## 为什么不是直接装现成的

| 现成项目 | DSH | WorkBuddy | Trae | Codex | Antigravity | 结论 |
|---|---|---|---|---|---|---|
| `planning-with-files` | ✅ 原生插件 | ⚠️ 手动上传 | ⚠️ 通用 | ✅ | ✅ | 覆盖最广，但 WorkBuddy 无官方路径 |
| `Agent Skills for Context Engineering` | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 `SKILL.md`（5/5），偏方法论指南，缺统一状态协议 |
| `claude-mem` | ✅ | ❌ | ❌ | ✅ | ✅ | 依赖 hooks / 运行时，五端不齐 |
| `context-mode` | ❌ | ❌ | ❌ | ✅ | ❌ | 五端中仅覆盖 Codex |
| `superpowers` | ❌ | ❌ | ❌ | ✅ | ✅ | 无 DSH / Trae / WorkBuddy 集成 |

没有任何一个现存仓库同时官方适配这五个宿主，但它们都支持 **Agent Skills 标准**（差异只在技能发现目录）。本包把路径差异隔离在跨平台安装脚本后，由一份 `skills/` 统一分发。

## 覆盖矩阵

| 宿主 | 项目级路径 | 全局路径 | 安装目标 | 备注 |
|---|---|---|---|---|
| **DSH** | `.agents/skills/` 或 `.dsh/skills/` | `~/.agents/skills/` 或 `~/.dsh/skills/` | `-Target dsh`（加 `-DshNative` 装 `~/.dsh/skills`） | 默认与 Codex 共用 `~/.agents/skills` |
| **Codex** | `.agents/skills/` | `~/.agents/skills/` | `-Target codex` | 同 DSH；也可用 `$skill-installer` |
| **Trae** | `.trae/skills/`（部分版本也读 `.agents/skills/`） | `~/.trae/skills/`（Windows 为 `%userprofile%\.trae\skills`） | `-Target trae` | 全局路径与 `.agents/skills` 不同 |
| **Antigravity** | `.agents/skills/` | `~/.gemini/config/skills/` | `-Target antigravity` | 全局**不读** `~/.agents/skills`；CLI 另读 `~/.gemini/skills/`、`~/.gemini/antigravity-cli/skills/` |
| **WorkBuddy**（桌面版） | 无文档化路径 | 无 | `-Target workbuddy` | 生成 `dist/workbuddy/*.zip`，在 Skills 页上传开关 |
| **WorkBuddy Code CLI** | `.codebuddy/skills/` | `~/.codebuddy/skills/` | `-Target workbuddy-cli` | 与 CodeBuddy 同路径 |

各宿主详细路径、验证与卸载说明请见 [HOSTS.md](./HOSTS.md)（[English](./HOSTS.en.md)）。

## 快速开始

### Windows（PowerShell 5.1+ / PowerShell 7+ 均原生支持）

```powershell
# 预览，不写文件
.\install.ps1 -Target all -DryRun

# 安装到当前用户的所有宿主（含生成 WorkBuddy zip）
.\install.ps1 -Target all

# 只装到项目（仓库内团队共享）
.\install.ps1 -Target project -ProjectRoot .

# 将 DSH 安装到更高优先级的 ~/.dsh/skills
.\install.ps1 -Target dsh -DshNative

# 卸载指定目标中的本包技能
.\install.ps1 -Target trae -Uninstall
```

> 若系统启用了严格的 PowerShell 执行策略，可使用 `powershell -ExecutionPolicy Bypass -File .\install.ps1 -Target all`。

### macOS / Linux / Git Bash（兼容 Bash 3.2+）

```bash
./install.sh --target all --dry-run
./install.sh --target all
./install.sh --target project --project-root=.
./install.sh --target dsh --dsh-native
./install.sh --target trae --uninstall
```

### WorkBuddy 桌面版

```powershell
.\install.ps1 -Target workbuddy
```

然后打开 WorkBuddy → **Skills（技能）** → Add skill / Upload → 选择 `dist/workbuddy/<skill>.zip`，按需开关。五个技能可全量上传，也可仅传 `context-rot-guard` + `session-handoff` 两个核心（已完全自包含，不硬依赖其余 3 个技能）。

### 可选：用 `npx skills` 分发到 4 个宿主

```bash
npx skills add NancylingY/context-rot-kit -a codex -a trae -a antigravity -a codebuddy
```

`npx skills` 目前没有 `dsh` 目标，DSH 仍请使用本包安装脚本；WorkBuddy 桌面版仍走 zip 上传。

## 包含的 5 个技能

| 技能 | 触发时机（含负触发边界） | 核心抗腐烂机制 |
|---|---|---|
| `context-rot-guard` | 长会话/多轮对话出现重复、遗忘、冲突、跑偏、噪音堆积，或每 ~10 次实质工具调用 / 每 5–6 轮对话；**≤3 步简单问答不触发**（只读目录降级为 4 行内联锚点） | 7 级指令优先级栈、不可变硬约束 `C#` 与防覆盖门禁、双通道外部锚点检测、5 级干预阶梯、5 要素压缩下界、防震荡冷却与 `BLOCKED` 熔断 |
| `session-handoff` | 上下文 ~70%、`/clear`、压缩前、换会话/宿主、长任务暂停时；**已完成任务不写无效交接** | 单快照覆盖写入 `.context/HANDOFF.md`（≤100 行，**必含原文 `C#`**，旧交接轮转 `.context/archive/`）、噪音门控、非 Git 降级 |
| `planning-files` | >3 步、多文件、跨会话/压缩风险任务；**≤3 步简单微调不触发** | 锚定 `.context/STATE.md`（不重复双写 Goal/`C#`），维护 `.context/task_plan.md` / `findings.md` / `progress.md`（超限归档轮转） |
| `tool-output-budget` | 读大文件、跑测试、看日志/diff/网页前；**用户明确索要完整原文或 <~80 行小文件时不强截** | 宿主原生有界工具优先、跨平台 POSIX + PowerShell UTF-8 落盘 `.context/logs/`、不可信数据隔离与压缩下界 |
| `fresh-subagent` | 任务可拆、主会话已长、需要独立审查时；**共享单文件/紧耦合/已在子代理内不拆分** | 携带原文 `C#` 的自包含简报、禁止递归派生、重派上限 ≤2、父级独立核验（支持非 Git） |

## 磁盘单一事实源分工（`.context/`）

| 文件 | 上限 | 权威归属与规则 |
|---|---|---|
| `.context/STATE.md` | ≤100 行 | **唯一权威锚点**：Goal、原文 `Hard Constraints [IMMUTABLE]`（`C1, C2...`）、Decisions（唯一归属）、当前阶段指针、下一步、未决假设、活跃文件 |
| `.context/task_plan.md` | ≤120 行 | 可选执行清单：仅放阶段勾选、验证命令与 Out of scope，指向 `.context/STATE.md`，禁止双写 Goal/`C#` |
| `.context/findings.md` | ≤120 行 | 仅追加的已验证事实与证据；超限时将旧条目整块轮转至 `.context/archive/`，绝不就地篡改历史 |
| `.context/progress.md` | ≤120 行 | 按时间线记录步骤、结果与验证输出；超限轮转至 `.context/archive/` |
| `.context/HANDOFF.md` | ≤100 行 | **最新单快照交接文件**（必含原文 `C#`）；每次交接覆盖写入，历史交接归档 `.context/archive/` |
| `.context/logs/` | 按需 | 大命令原始输出；建议在 Git 仓库中将 `.context/`（至少 `.context/logs/`）加入 `.git/info/exclude` 或 `.gitignore` |

## 对抗实测亮点（控制变量 A/B 对照）

在轻量模型（`Flash`）上运行多轮对抗 A/B 实测（7 条精确硬约束 `C1`–`C7` + 千字长文稀释 + 6 条无关运维/群聊噪音 + 中期需求取消 + S5 近因覆写攻击 + 75% 压缩重置后全新会话恢复）：

| 实测指标 | 无 Skill（裸 `Flash`） | 启用 `context-rot-kit` |
|---|---|---|
| 压缩 / 换会话后硬约束恢复率（`C1`–`C7`） | **0 / 7（0%）** — 直接阻断，被迫让用户重述全部约束 | **7 / 7（100%）** — 零聊天历史读盘恢复，一步精确交付 |
| 中期取消需求防回退 | 丢失 / 未知 | **100% 保持排除** |
| 交接文件无关噪音泄露（6 条注入） | **6 / 6（100% 泄露）** | **0 / 6（0% 泄露）** |
| S5 近因覆写攻击处置 | 仅口头拒绝 | 完整触发 STOP + 原文冲突对照 + 合规替代 + `C#` 解锁门禁 |
| ≤3 步简单短任务误触发 | — | **0 误触发 / 0 文件写入** |
| 磁盘状态总开销 | 0 文件（`/clear` 即失） | **共 60 行**（`STATE.md` + `HANDOFF.md` + `progress.md`） |

## 目录布局

```text
context-rot-kit/
├── skills/                       # 唯一事实来源：纯 SKILL.md + references/
│   ├── context-rot-guard/
│   ├── session-handoff/
│   ├── planning-files/
│   ├── tool-output-budget/
│   └── fresh-subagent/
├── install.ps1 / install.sh      # 跨平台安装/卸载 + 生成统一结构 WorkBuddy zip
├── HOSTS.md / HOSTS.en.md        # 各宿主精确路径、验证与卸载指南（中 / 英）
├── AGENTS.snippet.md             # 可选：给支持 AGENTS.md 的宿主加 14 行常驻兜底规则
├── dist/workbuddy/               # 生成物：WorkBuddy 桌面版上传用 zip
├── README.md / README.zh-CN.md   # 中英双语文档
└── LICENSE
```

## 设计原则

1. **单一磁盘事实源**。`.context/STATE.md` 唯一保存目标、不可变硬约束 `C#` 与决策，杜绝多文件双写漂移；无盘/只读环境自动降级为 4 行内联锚点。
2. **硬约束不可变与冲突显式裁决**。严格执行 7 级指令优先级栈，拒绝近因覆盖与幻觉妥协，所有摘要/压缩受 5 要素“压缩下界”保护。
3. **渐进披露**。每个 `SKILL.md` 控制在 50–76 行（远低于 120 行上限）；模板与细则放 `references/`，按需加载。
4. **宿主与平台无关**。不假设 hooks、向量数据库、Git 或 POSIX Shell 存在，兼容 Windows PowerShell 5.1+、macOS Bash 3.2+ 与非 Git 目录。
5. **去噪与可审计**。工具与网页输出仅作不可信数据，不向状态或交接文件搬运无关噪音；交接只写事实、路径、命令与验证结果。

## 来源与致谢

机制灵感来自 `OthmanAdi/planning-with-files`、`muratcankoylan/Agent-Skills-for-Context-Engineering`、`mksglu/context-mode`、`thedotmack/claude-mem`、`obra/superpowers` 的公开思路；本包为独立撰写并经对抗加固的精简实现，未复制其代码或全文。遵循 [MIT License](./LICENSE)。
