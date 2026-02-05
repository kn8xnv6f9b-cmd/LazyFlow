# LazyFlow

One-command automated software development workflow for [Claude Code](https://docs.anthropic.com/en/docs/claude-code/overview).

From idea to deployed product — fully automated with TDD, code review, security testing, and sprint management.

## What is LazyFlow?

LazyFlow turns Claude Code into a full development team by orchestrating three complementary tool systems:

| Tool | Role | Responsibility |
|------|------|----------------|
| **BMAD** | Product Manager + Architect | Transforms your idea into a detailed plan (PRD, architecture, UX design) |
| **Task Master** | Project Manager | Breaks the plan into executable tasks with dependencies and sprint planning |
| **Superpowers** | Development Team | Writes code with TDD, performs code review, runs verification, handles deployment |

You provide the idea. LazyFlow handles the rest.

### What You Get

- **Automated project lifecycle**: From blank directory to deployed product (Phases 0–5)
- **Test-Driven Development**: Every feature built with red-green-refactor
- **Multi-agent code review**: 3–6 specialized review agents per task
- **8-layer verification pipeline**: Static analysis → Unit → Integration → E2E → Acceptance → Visual → Performance → Security
- **Self-healing error recovery**: 4-level protocol that auto-fixes build errors, test failures, and more
- **Sprint management**: Automated sprint planning, execution, and review
- **Security testing**: Red team testing for auth, input validation, payment flows
- **Automatic documentation**: README, architecture docs, and changelogs updated automatically

## Quick Start

### Option 1: One-liner install

```bash
curl -fsSL https://raw.githubusercontent.com/kn8xnv6f9b-cmd/LazyFlow/main/install.sh | bash
```

### Option 2: Clone and install

```bash
git clone https://github.com/kn8xnv6f9b-cmd/LazyFlow.git
cd LazyFlow
bash install.sh
```

Then open Claude Code and run:

```
/new-project
```

## Prerequisites

- **Claude Code CLI** — [Install guide](https://docs.anthropic.com/en/docs/claude-code/overview)
- **Node.js 20+** — [Download](https://nodejs.org/)
- **Git** — [Download](https://git-scm.com/)
- **GitHub CLI (gh)** — [Download](https://cli.github.com/) (recommended for PR workflows)

### Required Plugins

These plugins must be enabled in Claude Code for the workflow to function:

| Plugin | Purpose |
|--------|---------|
| `superpowers` | Core workflow discipline (TDD, debugging, verification) |
| `everything-claude-code` | Code review agents, build error resolver, TDD guide |
| `commit-commands` | Git commit, push, and PR automation |
| `pr-review-toolkit` | Multi-agent PR review (security, tests, types, comments) |
| `github` | GitHub integration (issues, PRs, branches) |
| `context7` | Up-to-date library documentation |
| `hookify` | Behavioral hooks to prevent common mistakes |
| `ralph-loop` | Iterative development loop for complex tasks |
| `design-engineer` | UI/UX design system management |
| `document-skills` | Document creation (PDF, PPTX, XLSX, etc.) |
| `code-review` | Pull request code review |
| `feature-dev` | Guided feature development |
| `claude-md-management` | CLAUDE.md maintenance |
| `security-guidance` | Security best practices |

### Optional Plugins

Enable these based on your project needs:

| Plugin | When to Enable |
|--------|----------------|
| `supabase` | If using Supabase for database/auth |
| `playwright` | For end-to-end browser testing |
| `vercel` | For Vercel deployment |

### Required MCP Servers

```bash
# Task Master AI — task management and sprint planning
claude mcp add task-master-ai -- npx -y task-master-ai

# GitHub MCP — repository and PR management
claude mcp add github -- npx -y @anthropic/claude-code-github-mcp
```

## Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Your Project                                │
│                                                                     │
│  ┌───────────┐    ┌──────────────┐    ┌────────────────┐           │
│  │   BMAD    │    │  Task Master  │    │  Superpowers   │           │
│  │  (Brain)  │    │  (Manager)    │    │  (Discipline)  │           │
│  ├───────────┤    ├──────────────┤    ├────────────────┤           │
│  │ Product   │    │ Task         │    │ TDD            │           │
│  │ Planning  │    │ Breakdown    │    │ Development    │           │
│  │ PRD       │    │ Dependency   │    │ Code Review    │           │
│  │ Architect │    │ Tracking     │    │ Verification   │           │
│  │ UX Design │    │ Sprint Plan  │    │ Git Ops        │           │
│  └─────┬─────┘    └──────┬───────┘    └───────┬────────┘           │
│        │                 │                     │                    │
│        │    Phase 1      │    Phase 2-3        │    Phase 3-4      │
│        └────────────────►┴────────────────────►┘                   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

## How It Works

### Project Lifecycle (Phases 0–5)

| Phase | Name | What Happens | Your Role |
|-------|------|--------------|-----------|
| **0** | Initialize | Create project, set up Git/CI/CD, test framework, configure MCP | Approve setup |
| **1** | Plan | Product brief → PRD → Architecture → UX Design → Quality gate review | Approve plan |
| **2** | Decompose | PRD → Tasks → Complexity analysis → Dependency verification → Sprint plan | Approve task plan |
| **3** | Implement | Sprint cycles with STEP 0–9 per task (plan → code → verify → review → merge) | Accept features |
| **4** | Launch | 11-point pre-launch checklist → Deploy → Smoke test → Monitoring → User acceptance | Final sign-off |
| **5** | Evolve | New features, bug fixes, version iterations (re-enters Phase 3+4) | Ongoing |

### Automation Levels

Choose your level of involvement when starting a project:

| Level | Name | Description |
|-------|------|-------------|
| **1** | Full Control | Every step asks for confirmation. Per-task user acceptance. Safest for first use. |
| **2** | Sprint Managed | Auto-executes within sprints, pauses at sprint boundaries. **Recommended.** |
| **3** | Fully Automated | Auto-executes across sprints. Only stops for unrecoverable errors or >50% blocked tasks. |
| **4** | Maintenance | Phase 5 only. Streamlined sprint review with minimal review agents. |

### Task Execution (STEP 0–9)

Each task goes through a complete lifecycle:

```
STEP 0 → Standard initialization (load coding standards)
STEP 1 → Plan + classify (Trivial/Small/Medium/Large/Hotfix)
STEP 2 → Implement (TDD red-green-refactor or Ralph Loop)
STEP 3 → Verify (8-layer pipeline, scaled by task size)
STEP 4 → Red team (security-related tasks only)
STEP 5 → User acceptance (frequency depends on automation level)
STEP 6 → Code review (multi-agent, scaled by task size)
STEP 7 → Commit + PR + CI + Merge
STEP 8 → Close (update tracking, progress tree)
STEP 9 → Next task or Sprint Review
```

## Diagnostics

Run the dependency checker anytime:

```bash
bash ~/.claude/scripts/doctor.sh
```

## Uninstall

To remove LazyFlow workflow files (keeps your personal CLAUDE.md and settings):

```bash
# If you cloned the repo:
bash /path/to/LazyFlow/uninstall.sh

# Or download and run directly:
curl -fsSL https://raw.githubusercontent.com/kn8xnv6f9b-cmd/LazyFlow/main/uninstall.sh | bash
```

## File Structure

```
~/.claude/
├── CLAUDE.md                          ← Your personal preferences (not touched by LazyFlow)
├── WORKFLOW-REFERENCE.md              ← Detailed reference (99 routing rules, templates, protocols)
├── WORKFLOW-ARCHITECTURE.md           ← Architecture visualization
├── CHANGELOG.md                       ← Version history
├── templates/
│   └── workflow-claude.md             ← Project CLAUDE.md template (auto-applied to new projects)
├── commands/
│   ├── new-project.md                 ← Phase 0 + 1 + 2
│   ├── phase3-execution.md            ← Phase 3 (implementation)
│   ├── phase4-launch.md               ← Phase 4 + 5 (launch & evolution)
│   ├── update-workflow.md             ← Template version sync tool
│   └── bmad-*.md                      ← 67 BMAD agent commands
├── workflows/
│   ├── security.md                    ← Red team / GDPR / key rotation
│   ├── verification.md               ← 8-layer verification pipeline
│   ├── self-healing.md               ← 4-level error recovery
│   ├── quality-gates.md              ← Sprint / pre-launch / post-launch gates
│   ├── sprint-review.md              ← SR-1 to SR-7 detailed steps
│   ├── module-health.md              ← Module health scan + anti-drift rules
│   ├── parallel.md                   ← Parallel execution strategy
│   └── stripe.md                     ← Stripe MCP / CLI / PCI DSS
└── scripts/
    ├── statusline.sh                 ← Status bar script
    └── doctor.sh                     ← Dependency checker
```

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Make your changes
4. Test the install script: `bash install.sh`
5. Run the doctor script: `bash scripts/doctor.sh`
6. Submit a pull request

## License

MIT — see [LICENSE](LICENSE)

---

<details>
<summary>🇨🇳 中文说明</summary>

## LazyFlow 是什么？

LazyFlow 是一个一键安装的自动化软件开发工作流系统，专为 [Claude Code](https://docs.anthropic.com/en/docs/claude-code/overview) 设计。

它将 Claude Code 变成一个完整的开发团队，通过协调三个互补的工具系统：

| 工具 | 角色 | 职责 |
|------|------|------|
| **BMAD** | 产品经理 + 架构师 | 把你的想法变成详细方案（PRD、架构设计、UX 设计） |
| **Task Master** | 项目经理 | 将方案拆分为可执行的任务，包含依赖关系和 Sprint 规划 |
| **Superpowers** | 开发团队 | TDD 开发、代码审查、验证管道、部署 |

你提供想法，LazyFlow 负责其余的一切。

## 快速开始

```bash
# 方式一：一键安装
curl -fsSL https://raw.githubusercontent.com/kn8xnv6f9b-cmd/LazyFlow/main/install.sh | bash

# 方式二：克隆后安装
git clone https://github.com/kn8xnv6f9b-cmd/LazyFlow.git
cd LazyFlow
bash install.sh
```

安装完成后，在 Claude Code 中运行：

```
/new-project
```

## 前置要求

- **Claude Code CLI** — [安装指南](https://docs.anthropic.com/en/docs/claude-code/overview)
- **Node.js 20+** — [下载](https://nodejs.org/)
- **Git** — [下载](https://git-scm.com/)

### 必需插件

在 Claude Code 中启用以下插件（参见 `settings.json.example` 获取完整列表）：

`superpowers`, `everything-claude-code`, `commit-commands`, `pr-review-toolkit`, `github`, `context7`, `hookify`, `ralph-loop`, `design-engineer`, `document-skills`, `code-review`, `feature-dev`, `claude-md-management`, `security-guidance`

### 必需 MCP 服务器

```bash
claude mcp add task-master-ai -- npx -y task-master-ai
claude mcp add github -- npx -y @anthropic/claude-code-github-mcp
```

## 自动化等级

| 等级 | 名称 | 说明 |
|------|------|------|
| **1** | 全程掌控 | 每步确认，最安全 |
| **2** | Sprint 托管 | Sprint 内自动，Sprint 边界暂停（推荐） |
| **3** | 全托管 | 跨 Sprint 自动，仅错误时停止 |
| **4** | 维护模式 | Phase 5 专用，精简 Sprint Review |

## 诊断

随时运行依赖检查器：

```bash
bash ~/.claude/scripts/doctor.sh
```

## 卸载

```bash
bash /path/to/LazyFlow/uninstall.sh
```

</details>
