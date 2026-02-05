# Workflow Architecture Overview

> Last updated: 2026-02-04 | Template version: v1.4.1
> Refer to this file at any time for a full picture of the workflow.

---

## Quick Start (3-minute overview)

**What does this Workflow do?**

It helps you go from "an idea" to "a launched product", fully automated. All you need to do is:
1. Describe what you want to build (start with `/new-project`)
2. Approve key decisions (product plan, technical architecture)
3. Accept the final product (check if it's what you wanted)

**Division of labor across three tools:**

Think of these three tools as a team:

| Tool | Role Analogy | Responsible For | What You Do |
|------|-------------|----------------|-------------|
| **BMAD** | Product Manager + Architect | Turning your idea into a detailed plan | Approve the plan |
| **Task Master** | Project Manager | Breaking the plan into executable task lists | Approve the schedule |
| **Superpowers** | Development Team | Writing code, testing, deploying | Final acceptance |

**You only need to remember 3 commands:**
- `/new-project` -- Start a new project
- `continue` -- Resume previously interrupted work
- `progress` -- Check project progress

**Automation levels (chosen at project start):**
- **Level 1**: Asks for your confirmation at every step (recommended for first-time use)
- **Level 2**: Mostly automated, pauses at key checkpoints for your approval (recommended)
- **Level 3**: Nearly fully automated, only asks at the beginning and end

---

## 1. Three-Tool Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Your Project                                 │
│                                                                     │
│  ┌───────────┐    ┌──────────────┐    ┌────────────────┐           │
│  │   BMAD    │    │  Task Master  │    │  Superpowers   │           │
│  │  (Brain)  │    │  (Manager)    │    │  (Discipline)  │           │
│  ├───────────┤    ├──────────────┤    ├────────────────┤           │
│  │ Product   │    │ Task         │    │ TDD Dev        │           │
│  │ Planning  │    │ Breakdown    │    │ Code Review    │           │
│  │ PRD Gen   │    │ Dependency   │    │ Verification   │           │
│  │ Arch      │    │ Tracking     │    │ Pipeline       │           │
│  │ Design    │    │ Progress     │    │ Git Ops        │           │
│  │ UX Design │    │ Monitoring   │    │                │           │
│  │           │    │ Sprint Plan  │    │                │           │
│  └─────┬─────┘    └──────┬───────┘    └───────┬────────┘           │
│        │                 │                     │                    │
│        │    Phase 1      │    Phase 2-3        │    Phase 3-4      │
│        └────────────────►┴────────────────────►┘                   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

**Division of responsibilities**: BMAD handles "what to do" (Phase 1), Task Master handles "how much to do" (Phase 2), Superpowers handles "how to do it well" (Phase 3-4). There are 99 conflict routing rules between the three to prevent overstepping.

---

## 2. Project Lifecycle (Phase 0 -> 5)

```
Phase 0          Phase 1         Phase 2          Phase 3           Phase 4         Phase 5
Init             Planning        Breakdown         Execution          Launch          Evolution
─────────────►──────────────►──────────────►───────────────►──────────────►─────────┐
│               │                │                │                  │               │
│ Create Proj   │ Product Brief  │ PRD->Tasks     │ Sprint Cycle     │ Pre-launch 11 │ New Feat  │
│ Git/CI/CD    │ PRD            │ Complexity     │ ┌──────────┐    │ Deploy        │ Bug Fix   │
│ Test FW      │ Arch Doc       │ Analysis       │ │ Task Loop │    │ Smoke Test    │ Iteration │
│ MCP Verify   │ UX Design     │ Dep Verify     │ │ STEP 0-9 │    │ Monitor Cfg   │           │
│ Hookify      │ Quality Gate   │ Req Tracking   │ └──────────┘    │ User Accept   │           │
│               │ Review         │ Sprint Plan    │ Sprint Review    │ Launch List   │           │
└───────────────┴────────────────┴────────────────┴─────────────────┴──────────────┘
                                                                                     │
                                                        ┌───────────────────────────┘
                                                        │ Re-enter Phase 3+4
                                                        ▼ (selective execution)
```

**Phase transition gates**: Each arrow has strict pass conditions; all must be met before entering the next phase.

---

## 3. Single Task Execution Loop (STEP 0-9)

```
                    ┌─────────────────────────────────────────────────────────────┐
                    │           Phase 3: Full Lifecycle of Each Task              │
                    │                                                             │
                    │  STEP 0 ─── Standard Init (first time per Sprint)           │
                    │     │        Load coding standards + review methodology     │
                    │     ▼                                                       │
                    │  STEP 1 ─── Plan + Classify                                │
                    │     │        Get task -> classify complexity -> create branch│
                    │     │        Classes: Trivial / Small / Medium / Large / Hotfix│
                    │     ▼                                                       │
                    │  STEP 2 ─── Implement (TDD or Ralph Loop)                  │
                    │     │        Red -> Green -> Refactor / Iterative loop      │
                    │     │        UI/DB/API/Payment each has dedicated toolchain │
                    │     │        ► CHECKPOINT-A                                  │
                    │     ▼                                                       │
                    │  STEP 3 ─── Verify (8-layer pipeline, trimmed by class)    │
                    │     │        L1 Static -> L2 Unit -> L3 Integration -> L4 E2E│
                    │     │        -> L4b Accept -> L5 Visual -> L6 Perf -> L7 Security -> L8 A11y│
                    │     │        + PRD alignment check + Architecture alignment check│
                    │     ▼                                                       │
                    │  STEP 4 ─── Red Team (security-related tasks)              │
                    │     │        5 attack categories: Input/Auth/Business/Info Leak/Payment│
                    │     ▼                                                       │
                    │  STEP 5 ─── User Acceptance                                │
                    │     │        Level 1: per task │ Level 2: Sprint batch │ Level 3: deferred│
                    │     ▼                                                       │
                    │  STEP 6 ─── Code Review (multi-Agent, selected by class)   │
                    │     │        Small: 3 │ Medium: by type │ Large: 6+         │
                    │     │        ► CHECKPOINT-B                                  │
                    │     ▼                                                       │
                    │  STEP 7 ─── Commit + PR + CI + Merge                       │
                    │     │        Automated: commit -> push -> PR -> wait CI -> merge│
                    │     ▼                                                       │
                    │  STEP 8 ─── Close                                          │
                    │     │        Update status + traceability matrix + progress tree│
                    │     │        ► CHECKPOINT-C                                  │
                    │     ▼                                                       │
                    │  STEP 9 ─── Next (or Sprint Review)                        │
                    │     │        Trivial/Hotfix auto-continue; Small/Medium/Large check boundary│
                    │     └────────────────────────────►  Sprint Review             │
                    │                                                             │
                    └─────────────────────────────────────────────────────────────┘

 Task classification skip table:
 ┌──────────┬─────────────────────────────────────────────────────┐
 │ Trivial  │ STEP 1 -> 2 -> 3(L1+L2) -> 7 -> 8                 │
 │ Small    │ STEP 1 -> 2 -> 3(L1+L2+L4b) -> 6(3) -> 7 -> 8    │
 │ Medium   │ Full STEP 0-9                                      │
 │ Large    │ Full STEP 0-9 + task breakdown                     │
 │ Hotfix   │ STEP 1 -> 2 -> 3(L1+L2+L7) -> 7 -> 8             │
 └──────────┴─────────────────────────────────────────────────────┘
```

---

## 4. Self-Healing Protocol

```
  Error Occurs
     │
     ▼
 ┌─ L1 Auto Fix (budget: 3 attempts) ────────────────────────────────┐
 │  Build error -> build-error-resolver                               │
 │  Test failure -> systematic-debugging                              │
 │  Lint error -> eslint --fix                                        │
 │  MCP failure -> CLI fallback                                       │
 │  Fixed? ──── Yes -> Re-run only failed layers -> Continue          │
 └──── No ──┐                                                        │
             ▼                                                        │
 ┌─ L2 Deep Investigation (budget: 2 attempts) ──────────────────────┐
 │  4-stage debug: Gather evidence -> Pattern analysis -> Hypothesis  │
 │  verification -> Implement fix                                     │
 │  Fixed? ──── Yes -> Re-run full verification pipeline -> Continue  │
 └──── No ──┐                                                        │
             ▼                                                        │
 ┌─ L3 Rollback (budget: 1 attempt) ─────────────────────────────────┐
 │  Save progress -> Rollback to checkpoint -> Record ADR (why it    │
 │  failed)                                                           │
 │  Design minimal alternative -> Re-implement                        │
 │  Fixed? ──── Yes -> Re-run full verification pipeline -> Continue  │
 └──── No ──┐                                                        │
             ▼                                                        │
 ┌─ L4 User Escalation (terminal) ───────────────────────────────────┐
 │  Show: What broke + What was tried + Diagnostic info               │
 │  Options: Fix together / Skip task / Change requirements           │
 │  After user guidance -> Reset L1-L3 budgets -> Restart from L1    │
 │  Same task hits L4 3 times -> Must DEFER or split task             │
 └───────────────────────────────────────────────────────────────────┘

  Stall Guard (deadlock prevention):
  Ralph loop cap 15 iterations -> Self-heal L1-L4 -> Skip task (mark blocked) -> Sprint pause (>50% blocked)
```

---

## 5. Sprint Review (at the end of each Sprint)

```
 Last task in Sprint completed
     │
     ▼
 ┌─ SR-1 Alignment Audit ─────────────────────┐
 │  Architecture agent + PRD tracking + UI audit│
 │  Drift? -> Auto-create correction tasks      │
 ├─ SR-2 Code Health ──────────────────────────┤
 │  Dead code cleanup + Pattern extraction +    │
 │  DB audit + Performance                      │
 │  ★ Module Health Scan -> A-F grade -> Auto   │   <- Module-level evolution
 │    tasks (<=20% Sprint capacity + behavior   │   <- Drift prevention
 │    preservation constraint)                  │
 ├─ SR-3 Design System (if UI exists) ─────────┤
 │  Extract design patterns + Show current state│
 ├─ SR-4 Documentation ────────────────────────┤
 │  Auto-update README + CLAUDE.md learnings    │
 ├─ SR-5 Velocity Report ──────────────────────┤
 │  Task completion rate + Self-heal stats +    │
 │  Coverage + Performance                      │
 ├─ SR-6 User Demo (Level 2 only) ─────────────┤
 │  webapp-testing demo + User confirmation     │
 ├─ SR-7 Context Management ───────────────────┤
 │  Write checkpoint + Compress context         │
 └──────────────────────────────────────────────┘
     │
     ▼
  Next Sprint or Phase 3->4 transition
```

---

## 6. Automatic Module Evolution + Drift Prevention

```
 Sprint Review SR-2
     │
     ▼
 ┌─ Module Health Scan ──────────────────────────────────────────────┐
 │                                                                   │
 │  src/auth/       -> 8 files, 620 lines, complexity 4.2,          │
 │                     coverage 85% -> A (->)                        │
 │  src/api/        -> 12 files, 1100 lines, complexity 6.8,        │
 │                     coverage 72% -> B (↓)                         │
 │  src/components/ -> 15 files, 1800 lines, complexity 5.1,        │
 │                     coverage 68% -> C (↓)              <- Trigger!│
 │                                                                   │
 └───────────────────────────────┬───────────────────────────────────┘
                                 │ Score <= C
                                 ▼
                       Auto-create refactoring task
                                 │
         ┌───────────────────────┼───────────────────────┐
         ▼                       ▼                       ▼
   Defense 1: Capacity     Defense 2: Behavior     Defense 3: Arch
   Cap                     Preservation           Sync
   <=20% Sprint points     Test count no decrease  Module changed ->
   PRD tasks have priority Pass rate no decrease   update
                           Coverage no decrease    architecture.md
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 ▼
                       Defense 4: PRD Regression Gate
                       Re-verify affected requirements
                       REQ regressed -> rollback refactor
                                 │
                                 ▼
                       Defense 5: Scope Lock
                       Only modify files in declared scope
                       Modified out-of-scope -> FAIL
```

---

## 7. File Structure Map

```
~/.claude/
│
├── CLAUDE.md                          <- Global preferences (language/explanation style)
├── WORKFLOW-REFERENCE.md              <- Detailed reference (99 routes/templates/protocols, ~770 lines)
├── WORKFLOW-ARCHITECTURE.md           <- This file (architecture visualization)
│
├── templates/
│   └── workflow-claude.md             <- Project CLAUDE.md template (v1.4.1, ~220 lines)
│
├── commands/                          <- Execution guides (split by Phase)
│   ├── new-project.md                 <- Phase 0 + 1 + 2 (576 lines)
│   ├── phase3-execution.md            <- Phase 3 complete (671 lines)
│   ├── phase4-launch.md               <- Phase 4 + 5 (529 lines)
│   └── update-workflow.md             <- Template version sync tool
│
├── workflows/                         <- On-demand topic documents
│   ├── security.md                    <- Red team/GDPR/key rotation/HTTP security headers
│   ├── stripe.md                      <- Stripe MCP/CLI/PCI DSS
│   ├── verification.md                <- 8-layer verification pipeline + applicability matrix
│   ├── self-healing.md                <- 4-level self-healing + error recovery matrix
│   ├── quality-gates.md               <- Sprint gate/pre-launch gate/post-launch gate
│   ├── sprint-review.md               <- SR-1 to SR-7 detailed steps
│   ├── parallel.md                    <- Parallel execution strategy
│   └── module-health.md               <- Module health scan + drift prevention rules
│
├── scripts/
│   └── statusline.sh                  <- Status bar script
│
├── settings.json                      <- Claude Code config (permissions/plugins/MCP)
└── settings.local.json                <- Local override config
```

---

## 8. Automation Level Overview

```
          Level 1              Level 2              Level 3              Level 4
        Full Control         Sprint Managed        Fully Managed       Maintenance Mode
     ┌──────────────┐    ┌──────────────┐    ┌──────────────┐    ┌──────────────┐
     │ Asks at every │    │ Auto within  │    │ Auto across  │    │ Phase 5 only │
     │ step          │    │ Sprint       │    │ Sprints      │    │ Streamlined  │
     │ UAT per task  │    │ Pauses at    │    │ Only stops   │    │ Sprint       │
     │ Safest        │    │ Sprint       │    │ at L4        │    │ Review       │
     │               │    │ boundary     │    │ escalation   │    │ Max 2 review │
     │               │    │ Recommended  │    │ or >50%      │    │ Agents       │
     │               │    │              │    │ blocked      │    │              │
     └──────────────┘    └──────────────┘    └──────────────┘    └──────────────┘

  Mandatory pause points (all Levels):
  ├── Phase 1.5 Quality Gate Review
  ├── Phase 4.6 Final User Acceptance
  ├── Unresolvable Critical/High security issues
  └── >50% Sprint tasks blocked
```

---

## 9. MCP + Skill + Agent Toolchain

```
 MCP Servers (6 core + conditional)    Skills (~45)                   Agents (13)
 ┌───────────────┐                     ┌──────────────────┐          ┌───────────────────┐
 │ GitHub        │<- Repo/PR           │ brainstorming    │          │ build-error-      │
 │ Task Master   │<- Task Mgmt         │ tdd              │          │   resolver        │
 │ Context7      │<- Doc Query         │ systematic-debug │          │ security-reviewer │
 │ Supabase      │<- Database          │ verification     │          │ architect         │
 │ Playwright    │<- E2E Testing       │ commit-push-pr   │          │ refactor-cleaner  │
 │ Chrome DevTool│<- Perf Monitoring   │ design-engineer  │          │ doc-updater       │
 ├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤                     │ security-review  │          │ code-reviewer     │
 │ Stripe (cond) │<- Payment           │ ... +35 more     │          │ silent-failure    │
 │ When Has      │   Install plugin    └──────────────────┘          │ code-simplifier   │
 │ Payment       │                                                   │ comment-analyzer  │
 └───────┬───────┘                                                   │ pr-test-analyzer  │
         │                                                           │ type-design       │
         │ Every MCP has CLI fallback                                │ code-explorer     │
         ▼                                                           │ code-architect    │
  MCP fail -> Retry -> CLI fallback -> Both fail -> User escalation  └───────────────────┘
```

---

## 10. Session Recovery Mechanism

```
 New session starts
     │
     ▼
 Pre-flight Checklist (14 checks)
     │
     ├─ Last exit clean? ─── Yes -> Instant Resume (3 items: lock+status+SHA)
     │
     ├─ Status available? ── Yes -> Quick Recovery (7 checks)
     │
     └─ Other cases      ──────-> Full Pre-flight (14 checks)
                                │
                                ▼
                          Read PROJECT-STATUS.md
                          Read tasks.json
                          Check git log
                          Run npm test
                                │
                                ▼
                          "Last worked on Phase 3, Sprint 2, Task 7"
                          "Automation Level 2"
                          "Continue?"
```

---

> **How to use this document**: This is a read-only reference. Actual Workflow execution is driven by the three files under `commands/`. To modify the workflow, edit the corresponding source file, then use `/update-workflow` to sync to the project.
