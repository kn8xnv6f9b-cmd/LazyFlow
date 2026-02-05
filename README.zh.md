# LazyFlow

**English** | [中文](README.zh.md)

一键安装的自动化软件开发工作流，专为 [Claude Code](https://docs.anthropic.com/en/docs/claude-code/overview) 设计。

从想法到上线产品 —— 全程自动化，内置 TDD、代码审查、安全测试和 Sprint 管理。

## LazyFlow 是什么？

LazyFlow 将 Claude Code 变成一个完整的开发团队，通过协调三个互补的工具系统来工作：

| 工具 | 角色 | 负责什么 |
|------|------|----------|
| **BMAD** | 产品经理 + 架构师 | 把你的想法变成详细方案（PRD、架构设计、UX 设计） |
| **Task Master** | 项目经理 | 将方案拆分为可执行的任务，管理依赖关系和 Sprint 规划 |
| **Superpowers** | 开发团队 | 用 TDD 写代码、执行代码审查、运行验证管道、处理部署 |

你只需要提供想法，LazyFlow 负责其余的一切。

### 你会得到什么

- **自动化项目生命周期**：从空目录到上线产品（Phase 0–5）
- **测试驱动开发**：每个功能都用红-绿-重构的方式构建
- **多 Agent 代码审查**：每个任务 3–6 个专业审查 Agent
- **8 层验证管道**：静态分析 → 单元测试 → 集成测试 → E2E → 验收 → 视觉 → 性能 → 安全
- **自愈错误恢复**：4 级自动修复协议，自动处理构建错误、测试失败等
- **Sprint 管理**：自动化 Sprint 规划、执行和回顾
- **安全测试**：红队测试覆盖认证、输入验证、支付流程
- **自动文档更新**：README、架构文档和变更日志自动维护

## 快速开始

### 方式一：一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/kn8xnv6f9b-cmd/LazyFlow/main/install.sh | bash
```

### 方式二：克隆后安装

```bash
git clone https://github.com/kn8xnv6f9b-cmd/LazyFlow.git
cd LazyFlow
bash install.sh
```

安装完成后，打开 Claude Code 运行：

```
/new-project
```

## 前置要求

- **Claude Code CLI** — [安装指南](https://docs.anthropic.com/en/docs/claude-code/overview)
- **Node.js 20+** — [下载](https://nodejs.org/)
- **Git** — [下载](https://git-scm.com/)
- **GitHub CLI (gh)** — [下载](https://cli.github.com/)（推荐，用于 PR 工作流）

### 必需插件

以下插件必须在 Claude Code 中启用才能让工作流正常运行：

| 插件 | 用途 |
|------|------|
| `superpowers` | 核心工作流规范（TDD、调试、验证） |
| `everything-claude-code` | 代码审查 Agent、构建错误修复器、TDD 指南 |
| `commit-commands` | Git 提交、推送、PR 自动化 |
| `pr-review-toolkit` | 多 Agent PR 审查（安全、测试、类型、注释） |
| `github` | GitHub 集成（Issues、PR、分支） |
| `context7` | 实时获取最新的库文档 |
| `hookify` | 行为钩子，防止常见错误 |
| `ralph-loop` | 复杂任务的迭代开发循环 |
| `design-engineer` | UI/UX 设计系统管理 |
| `document-skills` | 文档创建（PDF、PPTX、XLSX 等） |
| `code-review` | Pull Request 代码审查 |
| `feature-dev` | 引导式功能开发 |
| `claude-md-management` | CLAUDE.md 维护 |
| `security-guidance` | 安全最佳实践 |

### 可选插件

根据项目需要启用：

| 插件 | 何时启用 |
|------|----------|
| `supabase` | 使用 Supabase 作为数据库/认证时 |
| `playwright` | 需要端到端浏览器测试时 |
| `vercel` | 部署到 Vercel 时 |

### 必需 MCP 服务器

```bash
# Task Master AI — 任务管理和 Sprint 规划
claude mcp add task-master-ai -- npx -y task-master-ai

# GitHub MCP — 仓库和 PR 管理
claude mcp add github -- npx -y @anthropic/claude-code-github-mcp
```

## 架构

```
┌─────────────────────────────────────────────────────────────────────┐
│                          你的项目                                     │
│                                                                     │
│  ┌───────────┐    ┌──────────────┐    ┌────────────────┐           │
│  │   BMAD    │    │  Task Master  │    │  Superpowers   │           │
│  │  (大脑)   │    │   (管理者)    │    │   (纪律)       │           │
│  ├───────────┤    ├──────────────┤    ├────────────────┤           │
│  │ 产品策划  │    │ 任务分解     │    │ TDD 开发       │           │
│  │ PRD 生成  │    │ 依赖追踪     │    │ 代码审查       │           │
│  │ 架构设计  │    │ 进度监控     │    │ 验证管道       │           │
│  │ UX 设计   │    │ Sprint 规划  │    │ Git 操作       │           │
│  └─────┬─────┘    └──────┬───────┘    └───────┬────────┘           │
│        │                 │                     │                    │
│        │    Phase 1      │    Phase 2-3        │    Phase 3-4      │
│        └────────────────►┴────────────────────►┘                   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

**职责划分**：BMAD 负责"做什么"（Phase 1），Task Master 负责"做多少"（Phase 2），Superpowers 负责"怎么做好"（Phase 3-4）。三者之间有 99 条冲突路由规则防止越权。

## 工作原理

### 项目生命周期（Phase 0–5）

| Phase | 名称 | 做什么 | 你的角色 |
|-------|------|--------|----------|
| **0** | 初始化 | 创建项目、配置 Git/CI/CD、测试框架、MCP 验证 | 审批配置 |
| **1** | 策划 | 产品简报 → PRD → 架构 → UX 设计 → 质量门审查 | 审批方案 |
| **2** | 分解 | PRD → 任务 → 复杂度分析 → 依赖验证 → Sprint 规划 | 审批任务计划 |
| **3** | 实施 | Sprint 循环，每个任务执行 STEP 0–9（计划 → 编码 → 验证 → 审查 → 合并） | 验收功能 |
| **4** | 发布 | 11 项预发布检查清单 → 部署 → 冒烟测试 → 监控 → 用户验收 | 最终签收 |
| **5** | 进化 | 新功能、Bug 修复、版本迭代（重新进入 Phase 3+4） | 持续参与 |

### 自动化等级

项目开始时选择你的参与程度：

| 等级 | 名称 | 说明 |
|------|------|------|
| **1** | 全程掌控 | 每步都问你确认，每个任务单独验收。首次使用最安全。 |
| **2** | Sprint 托管 | Sprint 内自动执行，Sprint 边界暂停让你审批。**推荐。** |
| **3** | 全托管 | 跨 Sprint 自动执行。仅在不可恢复的错误或 >50% 任务被阻塞时停止。 |
| **4** | 维护模式 | 仅 Phase 5 使用。精简 Sprint Review，最多 2 个审查 Agent。 |

### 任务执行循环（STEP 0–9）

每个任务都经历一个完整的生命周期：

```
STEP 0 → 标准初始化（加载编码标准）
STEP 1 → 计划 + 分类（Trivial / Small / Medium / Large / Hotfix）
STEP 2 → 实现（TDD 红-绿-重构 或 Ralph Loop 迭代）
STEP 3 → 验证（8 层管道，按任务大小裁剪）
STEP 4 → 红队测试（仅安全相关任务）
STEP 5 → 用户验收（频率取决于自动化等级）
STEP 6 → 代码审查（多 Agent，按任务大小选择）
STEP 7 → 提交 + PR + CI + 合并
STEP 8 → 关闭（更新追踪和进度树）
STEP 9 → 下一个任务 或 Sprint Review
```

### 任务分类快速路径

不同大小的任务走不同的路径，避免小任务走过重的流程：

| 分类 | 执行路径 |
|------|----------|
| **Trivial** | STEP 1 → 2 → 3（L1+L2 验证） → 7 → 8 |
| **Small** | STEP 1 → 2 → 3（L1+L2+L4b） → 6（3 个审查 Agent） → 7 → 8 |
| **Medium** | 完整 STEP 0-9 |
| **Large** | 完整 STEP 0-9 + 任务分解 |
| **Hotfix** | STEP 1 → 2 → 3（L1+L2+L7 安全） → 7 → 8 |

### 自愈协议（4 级错误恢复）

当出错时，工作流不会停下来 —— 它会自动尝试修复：

| 级别 | 名称 | 做什么 | 预算 |
|------|------|--------|------|
| **L1** | 自动修复 | 构建错误 → build-error-resolver；测试失败 → systematic-debugging；Lint → 自动修复 | 3 次 |
| **L2** | 深度调查 | 4 阶段调试：收集证据 → 模式分析 → 假设验证 → 实施修复 | 2 次 |
| **L3** | 回滚重做 | 保存进度 → 回滚到检查点 → 记录 ADR → 设计最小替代方案 | 1 次 |
| **L4** | 用户求助 | 展示诊断信息 → 用户选择：一起修 / 跳过 / 改需求 | 终端 |

### Sprint Review（每个 Sprint 结束时）

每个 Sprint 结束后自动运行 7 个检查步骤：

| 步骤 | 名称 | 内容 |
|------|------|------|
| **SR-1** | 对齐审计 | 架构合规 + PRD 需求追踪 + UI 一致性检查 |
| **SR-2** | 代码健康 | 死代码清理 + 模式提取 + DB 审计 + 模块健康扫描（A-F 评分） |
| **SR-3** | 设计系统 | 提取设计模式 + 显示当前状态（仅有 UI 的项目） |
| **SR-4** | 文档更新 | 自动更新 README + CLAUDE.md 学习记录 |
| **SR-5** | 速度报告 | 任务完成率 + 自愈统计 + 覆盖率 + 性能对比 |
| **SR-6** | 用户演示 | 功能演示 + 用户确认（仅 Level 2） |
| **SR-7** | 上下文管理 | 写入检查点 + 压缩上下文 |

## 诊断

随时运行依赖检查器：

```bash
bash ~/.claude/scripts/doctor.sh
```

输出示例：

```
LazyFlow Dependency Check
─────────────────────────
✅ Claude Code CLI      installed (v1.x.x)
✅ Node.js              installed (v22.x.x)
✅ git                  installed
✅ gh CLI               installed
─────────────────────────
Plugins:
✅ superpowers           enabled
✅ everything-claude-code enabled
❌ pr-review-toolkit     NOT FOUND → Enable in Claude Code settings
...
─────────────────────────
Result: 1 issue found. Fix it above.
```

## 卸载

移除 LazyFlow 工作流文件（保留你的个人 CLAUDE.md 和设置）：

```bash
# 如果你克隆了仓库：
bash /path/to/LazyFlow/uninstall.sh

# 或直接下载并运行：
curl -fsSL https://raw.githubusercontent.com/kn8xnv6f9b-cmd/LazyFlow/main/uninstall.sh | bash
```

## 文件结构

安装后，文件会被复制到 `~/.claude/` 目录：

```
~/.claude/
├── CLAUDE.md                          ← 你的个人偏好（LazyFlow 不会修改）
├── WORKFLOW-REFERENCE.md              ← 详细参考（99 条路由规则、模板、协议）
├── WORKFLOW-ARCHITECTURE.md           ← 架构可视化
├── CHANGELOG.md                       ← 版本历史
├── templates/
│   └── workflow-claude.md             ← 项目 CLAUDE.md 模板（自动应用到新项目）
├── commands/
│   ├── new-project.md                 ← Phase 0 + 1 + 2
│   ├── phase3-execution.md            ← Phase 3（实施）
│   ├── phase4-launch.md               ← Phase 4 + 5（发布与进化）
│   ├── update-workflow.md             ← 模板版本同步工具
│   └── bmad-*.md                      ← 67 个 BMAD Agent 命令
├── workflows/
│   ├── security.md                    ← 红队测试 / GDPR / 密钥轮换
│   ├── verification.md               ← 8 层验证管道
│   ├── self-healing.md               ← 4 级错误恢复
│   ├── quality-gates.md              ← Sprint / 预发布 / 发布后质量门
│   ├── sprint-review.md              ← SR-1 到 SR-7 详细步骤
│   ├── module-health.md              ← 模块健康扫描 + 防漂移规则
│   ├── parallel.md                   ← 并行执行策略
│   └── stripe.md                     ← Stripe MCP / CLI / PCI DSS
└── scripts/
    ├── statusline.sh                 ← 状态栏脚本
    └── doctor.sh                     ← 依赖检查器
```

## 贡献

欢迎贡献！请：

1. Fork 本仓库
2. 创建功能分支（`git checkout -b feature/my-feature`）
3. 提交你的修改
4. 测试安装脚本：`bash install.sh`
5. 运行诊断脚本：`bash scripts/doctor.sh`
6. 提交 Pull Request

## 许可证

MIT — 查看 [LICENSE](LICENSE)
