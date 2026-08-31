# Learning Project Framework

一个以文件为状态、以实践为证据、以 Agent 为教师助手的轻量学习脚手架。

它管理的是学习流程和知识沉淀，不绑定 VS Code、Obsidian 或其他具体工具。学习不同学科时，可以让 Agent 读取这套脚手架，按模板初始化一套新的学科学习仓库；具体使用什么工具，由学科和个人习惯决定。

它不保存全部聊天，也不追求自动生成完整课程。它只维护足够的信息，让你随时能够继续学习、复现实验，并逐渐形成可信的个人知识库。

## 快速开始

1. 在 `learner/profile.md` 写下背景、目标和约束。
2. 与 Agent 讨论学科范围，由 Agent 协助填写 `blueprint/map.md` 和 `blueprint/roadmap.md`。
3. 创建 `modules/01-主题/`，分别从 `templates/module-README.md` 和 `templates/module.md` 创建模块入口与说明。
4. 在模块的 `units/单元名/` 下组织笔记、疑惑和实验；需要实操时，从 `templates/lab.md` 创建实验任务书。
5. 每次结束前，让 Agent 执行“整理这次学习”。

日常只需要使用四种交互：

- **继续学习**：读取当前状态，确定本次目标并开始教学。
- **开始实验**：创建或继续一个实验，先预测，再操作和验证。
- **整理这次学习**：提炼有效内容并更新状态。
- **检查我的掌握情况**：用解释、变式问题或新任务验证能力。

## 文件职责

```text
AGENTS.md              Agent 的教学和写入协议（简明硬规则）
guides/                流程与写作规范（learning-workflow.md 为完整参考）
learner/               相对稳定的学习者信息与当前状态
blueprint/             学科地图（含主线引子）和阶段路线
modules/               按主题组织的知识单元：README 入口、module、notes、labs、questions
inbox/                 计划外知识暂存区（零门槛捕获，定期清理）
archive/               完结模块归档（仍参与复习）
journal/               必要时保留的过程记录
templates/             新建学习单元、实验、疑惑卡、题库的模板
scripts/               结构自检脚本（断链检查、结构不变量检查）
```

三类内容必须分开：

| 内容 | 位置 | 要求 |
| --- | --- | --- |
| 学习过程 | `journal/` | 可以零散，不要求成为正式知识 |
| 稳定知识 | `modules/` | 已理解、验证，并用自己的语言整理 |
| 当前状态 | `learner/state.md` | 简短且保持最新，便于下一次继续 |

## 最小学习闭环

```text
读取状态 → 确定本次目标 → 学习或实验 → 提交证据 → 复盘 → 更新状态
```

“看过”“做过”和“掌握”不是一回事。掌握至少需要一种可检查证据：能够独立解释、完成实验、解决变式问题，或在综合项目中正确运用。

## 可选工具建议

工具是学习活动的载体，不是本脚手架的组成部分。选择工具时优先考虑：文件可导出、数据可控、结果可复现，以及不会阻碍 Agent 读取和更新文档。

### 文档和知识整理

- **纯 Markdown + Git**：最简单、最透明，适合作为默认方案。
- **Obsidian**：适合双链、标签、图谱和间隔复习；建议把 Markdown 文件作为事实来源，插件只提供视图和辅助操作。
- **Logseq**：适合日常大纲式记录和双向链接。
- **Quarto / Jupyter Book**：适合把带代码、公式和计算结果的笔记发布成可复现文档。

### 代码和工程实践

- **VS Code**：适合代码、终端、调试器、测试和工程文件集中协作。
- **JetBrains IDE**：适合需要强类型分析、重构和复杂调试的项目。
- **JupyterLab**：适合数据分析、数学推导和交互式实验。
- **Docker / Dev Containers**：适合固定实验环境，减少“在我机器上能运行”的问题。

### Agent 和检索

- **Codex、Claude Code、Cursor 等 Agent 工具**：作为学习过程中的教师、结对编程者和实验指导者。
- **Khoj、AnythingLLM 等本地知识助手**：当文档规模变大后，可作为检索和问答入口，但不替代仓库中的原始 Markdown。

### 工具使用原则

- 不因为工具提供了功能，就额外制造一份重复知识。
- 工具中的重要内容应能导出或同步回仓库。
- 插件生成的索引、缓存和配置不应成为唯一事实来源。
- 实验结果优先保存命令、日志、代码和报告，而不是只保留截图。
- 具体学科可以在自己的 `README.md` 中声明推荐工具，但不应修改核心模板的含义。

## 图片与图示

图片资源跟随所属笔记或实验保存，实验截图放在 `evidence/`，解释性图示优先使用 Markdown 中的 Mermaid。复杂图同时保留可编辑源文件和导出的 SVG。每张有长期价值的图片都应有 alt 文本、图注和正文解释。

详细规则见 [`guides/media-and-diagrams.md`](guides/media-and-diagrams.md)，可以使用 `scripts/check-markdown-assets.ps1` 检查 Markdown 中失效的本地图片链接。

## 自检

在 Windows PowerShell 执行策略较严格的环境中，使用进程级 Bypass 运行统一检查；它不会修改系统策略：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/check.ps1
```

结构检查自身的回归样例可单独运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/test-check-structure.ps1
```

需要查看当前复习队列时运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/list-review-items.ps1
```
