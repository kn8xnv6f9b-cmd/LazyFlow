# Workflow Reference Details

This file contains detailed reference content for the Three-Tool Workflow.
Main workflow rules are in the project-level CLAUDE.md (generated from `~/.claude/templates/workflow-claude.md` during Phase 0). Read specific sections here on demand.

## Table of Contents
- [Team Role Simulation](#team-role-simulation)
- [Full Conflict Resolution Table](#full-conflict-resolution-table)
- [Pre-flight Checklist Details](#pre-flight-checklist-details)
- [Sandbox Compatibility Notes](#sandbox-compatibility-notes)
- [Per-Task Cycle Details](#per-task-cycle-details)
  - [Review Agent Matrix](#review-agent-matrix)
  - [Hotfix Fast Track](#hotfix-fast-track)
- [Verification Pipeline Details](#verification-pipeline-details)
- [Verification Layer Applicability Matrix](#verification-layer-applicability-matrix)
- [Red Team Attack Vectors](#red-team-attack-vectors)
- [Self-Healing Protocol Details](#self-healing-protocol-details)
  - [Error Recovery Decision Matrix](#error-recovery-decision-matrix)
- [Quality Gates Details](#quality-gates-details)
- [Sprint Review Details](#sprint-review-details)
- [Parallel Execution Strategy & State Tracking](#parallel-execution-strategy--state-tracking)
- [Post-Deploy Monitoring & Rollback](#post-deploy-monitoring--rollback)
- [Incident Response Plan](#incident-response-plan)
- [Rollback Drill](#rollback-drill)
- [User Journey Checklist](#user-journey-checklist)
- [Ralph Loop Prompt Template](#ralph-loop-prompt-template)
- [Skill Initialization Registry](#skill-initialization-registry)
- [Phase 5 Protocol](#phase-5-protocol)
- [Traceability Matrix Details](#traceability-matrix-details)
- [Checkpoint Format Template](#checkpoint-format-template)
- [Recovery Protocol Details](#recovery-protocol-details)
- [Idempotency Rules](#idempotency-rules)
- [Progress Tree Template](#progress-tree-template)
- [External Reference Pointers](#external-reference-pointers)

---

## Team Role Simulation

| Team Role | Simulated By | Primary Tools |
|---|---|---|
| Product Manager | BMAD PM Agent | `/bmad-bmm-create-product-brief`, `/bmad-bmm-create-prd`, `/superpowers:brainstorming` |
| Product Owner | User + BMAD | Quality gate approvals, UAT |
| Solution Architect | BMAD Architect Agent | Architecture docs, `/architecture-decision-records` |
| UX Designer | BMAD UX Agent | `/design-engineer:init`, `/document-skills:frontend-design` |
| Frontend Developer | Superpowers TDD | `/everything-claude-code:frontend-patterns`, Playwright MCP |
| Backend Developer | Superpowers TDD | `/everything-claude-code:backend-patterns`, `/api-design-principles` |
| Database Admin | Supabase MCP | `apply_migration`, `get_advisors`, `/implement-crud` |
| QA Engineer | Verification Pipeline | `/everything-claude-code:e2e`, Red Team Protocol |
| Security Engineer | Security Review + Red Team | `/everything-claude-code:security-review`, OWASP checks |
| DevOps / SRE | Vercel + Monitoring | `/vercel:deploy`, Chrome DevTools MCP, post-deploy checks |
| Scrum Master | Task Master AI | `next_task`, velocity tracking, sprint review |
| Code Reviewer | PR Review Toolkit (6 agents) | `/pr-review-toolkit:review-pr`, `/code-review-excellence` |
| Performance Engineer | Chrome DevTools MCP | `performance_start_trace`, `performance_analyze_insight` |
| Tech Writer | Doc Automation | `/claude-md-management:revise-claude-md`, `/document-skills:doc-coauthoring` |
| Release Manager | Git + Deploy Pipeline | `/commit-commands:commit-push-pr`, `/superpowers:finishing-a-development-branch` |

## Full Conflict Resolution Table (Consolidated)

When tools have overlapping capabilities, use this ownership. Grouped by category. Top 20 rules also in CLAUDE.md.

### Core Workflow

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Brainstorming | BMAD via `/superpowers:brainstorming` | ~~ad-hoc brainstorming~~ |
| Planning & PRD | BMAD: `/bmad-bmm-create-prd` + `/bmad-bmm-create-architecture` | ~~Superpowers writing-plans/executing-plans~~ |
| Task decomposition & expansion | Task Master `parse_prd`, `expand_task`, `get_task` | ~~BMAD Scrum Master~~ |
| Plan execution loop | Task Master `next_task` cycle | ~~Superpowers executing-plans (within Task Master projects)~~ |
| Implementation planning | BMAD `/bmad-bmm-create-architecture` (Phase 1) OR Task Master `expand_task` (Phase 3) | ~~everything-claude-code:plan~~ |
| Code implementation | Superpowers TDD `/superpowers:test-driven-development` | ~~BMAD Developer Agent, everything-claude-code:tdd~~ |
| Iterative refinement | `/ralph-loop:ralph-loop` (cancel: `/ralph-loop:cancel-ralph`) | ~~single-pass for iterative tasks~~ |

### Quality & Review

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Code review (multi-agent) | `/pr-review-toolkit:review-pr` + `/superpowers:receiving-code-review` | ~~BMAD code-review, everything-claude-code:code-reviewer, superpowers:code-reviewer, feature-dev:code-reviewer~~ |
| Code review methodology | `/code-review-excellence` | ~~ad-hoc review criteria~~ |
| Review request preparation | `/superpowers:requesting-code-review` | ~~ad-hoc review requests~~ |
| Verification | `/superpowers:verification-before-completion` | — |
| Debugging | `/superpowers:systematic-debugging` | — |
| Build error resolution | `everything-claude-code:build-error-resolver` agent | ~~manual trial-and-error~~ |
| PRD + architecture drift | PRD alignment check + Sprint Alignment Audit + architect agent | ~~building wrong thing~~ |

### Security

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Security review (design-time) | `/everything-claude-code:security-review` skill (Step 2) | — |
| Security review (post-impl) | `everything-claude-code:security-reviewer` agent (Step 6) | ~~reusing design-time skill~~ |
| Env var / secrets audit | `/everything-claude-code:security-review` skill | ~~manual grep~~ |

### Git & Deployment

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Git commit/PR/push | `/commit-commands:commit-push-pr` | ~~manual git push~~ |
| Git merge & finish | `/superpowers:finishing-a-development-branch` | ~~manual gh pr merge~~ |
| Git branch cleanup | `/commit-commands:clean_gone` | ~~manual cleanup~~ |
| Git worktrees | `/superpowers:using-git-worktrees` | — |
| Deployment | `/vercel:setup` + `/vercel:deploy` + `/vercel:logs` | ~~manual CLI~~ |

### Patterns & Standards

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Coding standards | `/everything-claude-code:coding-standards` | ~~no standards baseline~~ |
| Frontend patterns | `/everything-claude-code:frontend-patterns` | ~~inconsistent patterns~~ |
| Backend patterns | `/nodejs-backend-patterns` (Node.js/Express) OR `/everything-claude-code:backend-patterns` (other) | ~~guessing best practices~~ |
| API design | `/api-design-principles` | ~~ad-hoc endpoint naming~~ |
| Architecture decisions | `/architecture-decision-records` | ~~undocumented decisions~~ |

### UI & Design

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| UI implementation | `/design-engineer:init` + `/document-skills:frontend-design` | ~~unstyled code-only~~ |
| Design pattern extraction | `/design-engineer:extract` + `/design-engineer:status` | ~~manual pattern docs~~ |
| Web app UI testing | `/document-skills:webapp-testing` | ~~manual browser testing~~ |

### Testing & Performance

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| E2E testing | `/everything-claude-code:e2e` (Playwright) | ~~manual browser testing~~ |
| Visual verification | Playwright MCP `browser_take_screenshot` | ~~Chrome DevTools screenshot~~ |
| Accessibility testing | Playwright MCP (axe-core via `browser_evaluate`) | ~~manual a11y checks~~ |
| Performance measurement | Chrome DevTools MCP (`performance_start_trace`, `analyze_insight`) | ~~lighthouse CLI only~~ |
| Network/Console monitoring | Chrome DevTools MCP (`list_network_requests`, `list_console_messages`) | ~~manual DevTools~~ |

### Supabase (if DB Backend)

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| CRUD + RLS | `/implement-crud` skill | ~~manual SQL + RLS~~ |
| DB operations | Supabase MCP (`apply_migration`, `execute_sql`, `list_tables`, `generate_typescript_types`) | ~~supabase CLI~~ |
| DB branching | Supabase MCP `create_branch` + `merge_branch` (destructive changes only) | ~~modifying production directly~~ |
| DB audit | Supabase MCP `get_advisors` (security + performance) + `get_logs` | ~~manual dashboard~~ |

### Stripe (if Has Payment)

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| All Stripe operations | Stripe MCP + CLI (see `~/.claude/workflows/stripe.md`) | ~~Stripe Dashboard~~ |

### Documentation & Learning

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Documentation lookup | Context7 MCP (`resolve-library-id` + `query-docs`) | ~~manual web search~~ |
| Doc auto-generation | `everything-claude-code:doc-updater` agent | ~~outdated docs~~ |
| Doc co-authoring | `/document-skills:doc-coauthoring` | ~~ad-hoc doc writing~~ |
| CLAUDE.md update/audit | `/claude-md-management:revise-claude-md` + `claude-md-improver` | ~~manual editing~~ |
| Pattern extraction | `/everything-claude-code:continuous-learning` + `/superpowers:writing-skills` | ~~forgetting patterns~~ |
| Skill creation | `/document-skills:skill-creator` | ~~manual skill files~~ |

### GitHub & Project

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Repository + issues + PRs | GitHub MCP (`create_repository`, `issue_write`, `search_issues`, `pull_request_read`, `search_code`) | ~~manual GitHub UI~~ |
| Parallel execution | `/superpowers:subagent-driven-development` + `/superpowers:dispatching-parallel-agents` (see `~/.claude/workflows/parallel.md`) | ~~sequential-only~~ |
| Progress tracking | Task Master status + progress tree | — |
| Context management | `/everything-claude-code:strategic-compact` | — |
| Project guardrails | `/hookify:hookify` + `/hookify:writing-rules` | ~~hoping nothing goes wrong~~ |
| Automation recommendations | `/claude-code-setup:claude-automation-recommender` (Phase 0) | ~~manual setup~~ |

### Phase 5 (Evolution)

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Feature development | `/feature-dev:feature-dev` | ~~ad-hoc implementation~~ |
| Codebase exploration | `feature-dev:code-explorer` agent | ~~modifying unfamiliar code~~ |
| Feature architecture | `feature-dev:code-architect` agent | ~~ad-hoc feature design~~ |
| Dead code cleanup | `everything-claude-code:refactor-cleaner` agent | ~~accumulating dead code~~ |
| Architecture analysis | `everything-claude-code:architect` agent | ~~undetected drift~~ |

## Pre-flight Checklist Details

Full 14-item Pre-flight Checklist, run at every session start. The template CLAUDE.md references this section for details.

```
 0. Concurrent session check (.claude-lock):
    - Check if .claude-lock file exists in project root
    - If exists: read PID → check if process running (`kill -0 $PID`)
    - Running → WARN user: "Another Claude session may be active"
    - Stale (>2h old OR dead PID) → remove .claude-lock → continue
 1. Read PROJECT-STATUS.md → extract state:
    - Current phase, step, automation level, config flags
    - Skill init flags, sprint progress, Tasks in Current Sprint
    - If file missing → start fresh (Phase 0 or reconstruct)
 2. Check Automation Level + config flags:
    - Verify Level 1-4 is set → determines pause/approval behavior
    - Read: Has UI, DB Backend, Has Auth, Has Payment
 3. Check skill init flags:
    - Standards Baseline Initialized, Review Methodology Initialized
    - Design System Initialized, Hookify Guardrails Initialized
 3b. Template version check:
    - Compare project CLAUDE.md `WORKFLOW-TEMPLATE-START` version with `~/.claude/templates/workflow-claude.md` version
    - Match → continue; Differ → WARN: "Template has a new version (vX.X → vY.Y). Run /update-workflow to sync."
    - Non-blocking: warn only, do not stop
 4. git status → if dirty → show diff, ask user:
    - Uncommitted changes may indicate interrupted session
    - User decides: stash, commit, or discard
 5. git log -1 → verify SHA + branch match checkpoint:
    - Compare HEAD SHA with checkpoint.git_sha
    - Match → safe to resume; Diverge → ask user (restore vs continue)
 6. Task Master get_tasks → verify consistency:
    - Tasks.json SHA matches checkpoint.tasks_json_hash
    - No orphaned in_progress tasks (should be done or pending)
    - Task statuses consistent with PROJECT-STATUS.md
 7. npm test (silent, --passWithNoTests, 60s timeout):
    - Timeout → warn but don't block
    - Failure → Self-Healing L1 (test fix) before proceeding
    - Framework broken (can't run at all) → report to user
 8. Check for merge conflicts (git diff --check):
    - Unresolved markers → must fix before any work
 9. Verify no orphaned branches:
    - Branches without open PRs or active tasks → warn
10. Create .claude-lock (best-effort):
    - Write PID + timestamp; stale handled by check 0
11. Report: current phase/step/level + anomalies:
    - Display summary of all checks
12. Ask user "Continue?"
```

**Instant Resume conditions**: next_action in {NEXT_TASK, SPRINT_REVIEW, CLOSE, AWAIT_USER, INIT} + no .claude-lock conflict + PROJECT-STATUS.md exists + SHA matches → run only checks 0, 1, 5 + 10-12. ANY fail → fall through to Quick Recovery.

**Quick Recovery conditions**: Clean git tree + valid next_action → run checks 0-5 + 10-12. External Edit Guard: tasks.json SHA differs → force check 6. ANY of 0-5 fails → full Pre-flight.

## Sandbox Compatibility Notes

The Three-Tool Workflow relies heavily on external integrations that operate outside Claude Code's sandbox:

**MCP Servers** (GitHub, Supabase, Playwright, Chrome DevTools, Context7, Task Master): These make network calls, access filesystems, and interact with external services. They are not subject to sandbox file/network restrictions. Stripe MCP is conditional — install the plugin during Phase 0 only when `Has Payment = yes`.

**Skills**: Skill invocations may trigger MCP calls or CLI commands that bypass sandbox limitations.

**CLI Fallback Chain**: When MCP servers are unavailable, the workflow falls back to CLI tools (gh, supabase, stripe, npx playwright, npx lighthouse). These CLI tools also operate outside the sandbox.

**If a sandbox restriction blocks an operation**:
1. Check if an MCP equivalent exists (prefer MCP over direct CLI)
2. Use the CLI fallback chain documented in `~/.claude/commands/phase3-execution.md` § "MCP Fallback Chain"
3. If both MCP and CLI fail due to sandbox → escalate to user: request sandbox exception or manual execution

## Per-Task Cycle Details

Detailed sub-steps for each STEP in the Per-Task Execution Cycle.

### STEP 0 — INIT (once per Sprint)

```
├─ /everything-claude-code:coding-standards (check "Standards Baseline Initialized" flag)
└─ /code-review-excellence (check "Review Methodology Initialized" flag)
```

### STEP 1 — PLAN + CLASSIFY

```
├─ Task Master: next_task → get_task (read full details + dependencies + acceptance criteria)
├─ CLASSIFY task complexity:
│   ├─ Trivial: ≤1 file, no logic change (typo, CSS tweak, config value)
│   ├─ Small: 1-2 files, single concern
│   ├─ Medium: 3-5 files, standard complexity
│   ├─ Large: >5 files or multiple concerns → mandatory expand_task → subtasks → first subtask
│   └─ Hotfix: production emergency, ≤2 files, user-marked → requires user confirmation
├─ Create feature branch: /superpowers:using-git-worktrees (parallel) OR git checkout -b (sequential)
├─ Context7 MCP: resolve-library-id + query-docs (if unfamiliar library)
├─ If next_task returns NO tasks: check blockers → resolve OR close Sprint → Sprint Review
└─ Record classification in CHECKPOINT
```

### STEP 2 — IMPLEMENT (TDD / Ralph Loop)

```
├─ Determine task type(s): can be MULTIPLE simultaneously (e.g., Auth = UI + DB + API + Auth)
├─ Determine execution mode:
│   ├─ Ralph Loop: task has [ralph] tag OR auto-detect (perf optimization, complex refactor >3 files,
│   │   test coverage improvement, UI polish)
│   └─ Standard TDD: all other tasks
├─ [If Ralph Loop]:
│   ├─ Compose prompt from Ralph Loop Prompt Template (see below)
│   ├─ /ralph-loop:ralph-loop "<prompt>" --max-iterations 15 --completion-promise "TASK COMPLETE"
│   ├─ Loop ends on <promise>TASK COMPLETE</promise> OR max iterations
│   ├─ After loop → CHECKPOINT → STEP 3 (no pause)
│   └─ Max iterations without convergence → proceed to STEP 3 (Stall Guard)
├─ [Standard TDD — below]:
├─ [If UI task — Has UI = yes AND touches frontend]: run BEFORE TDD
│   ├─ /design-engineer:init (once per project — check flag)
│   ├─ /document-skills:frontend-design (per component)
│   └─ /everything-claude-code:frontend-patterns
├─ /superpowers:test-driven-development: RED → GREEN → REFACTOR
├─ [If DB/API task]: (additive)
│   ├─ /implement-crud (CRUD) OR Supabase MCP apply_migration (schema-only)
│   ├─ Supabase MCP create_branch → test → merge_branch (ONLY for destructive changes)
│   ├─ Supabase MCP generate_typescript_types (after schema change)
│   ├─ Supabase MCP get_advisors type="security" (after migration)
│   ├─ /everything-claude-code:backend-patterns OR /nodejs-backend-patterns (mutually exclusive)
│   └─ /api-design-principles
├─ [If Auth/Input/API task]: (additive)
│   └─ /everything-claude-code:security-review (design-time)
├─ [If Payment task — Has Payment = yes]: (additive)
│   ├─ Stripe MCP: create products/prices/checkout sessions
│   ├─ Stripe CLI: stripe listen --forward-to localhost:3000/api/webhooks/stripe
│   ├─ Verify: webhook signature, idempotency keys, server-side amount enforcement
│   ├─ /everything-claude-code:security-review (PCI DSS check)
│   ├─ Chrome DevTools MCP: verify card data goes to api.stripe.com only
│   └─ Test keys only (sk_test_ / pk_test_)
├─ Context7 MCP: resolve-library-id + query-docs for unfamiliar library APIs used in this task
├─ CHECKPOINT: save state (task_step=2, next_action="VERIFY")
└─ On build error → everything-claude-code:build-error-resolver agent
```

### STEP 3 — VERIFY (scoped by classification)

```
├─ /superpowers:verification-before-completion
├─ Verification scope by classification:
│   ├─ [Trivial]: L1 + L2 only (scoped to changed files via --findRelatedTests)
│   ├─ [Small]: L1 + L2 + L4b
│   ├─ [Medium/Large]: Full pipeline layers 1-8 per Applicability Matrix
│   └─ [Hotfix]: L1 + L2 + L7 (security) only
├─ For Medium/Large: Run layers 1-4b (fail-fast per layer, NOT across parallel layers)
│   NOTE: When running layers in parallel (e.g., L1+L2), if one fails, wait for both to finish,
│   then address failures before proceeding.
├─ For Medium/Large: Run layers 5-8 (applicable, same approach)
├─ Incremental optimization: for ≤2 file changes, use --findRelatedTests first;
│   run full suite only if scoped tests fail or on explicit request
├─ Acceptance Criteria Verification:
│   ├─ Read criteria from Task Master get_task
│   ├─ For each criterion: test → PASS/FAIL/PARTIAL with evidence
│   ├─ ALL must PASS; FAIL/PARTIAL → Self-Healing → re-test
│   └─ Log results in PR description
├─ PRD alignment (Layer 4b cross-ref) [Medium/Large only]
├─ Architecture alignment: everything-claude-code:architect agent [Medium/Large only]
├─ ANY failure → Self-Healing Protocol
└─ Next: RED_TEAM if Medium/Large + security-relevant, else UAT or REVIEW per classification
   Security-relevant = user input, auth, authz, API endpoints, data storage, file uploads, payment, external APIs
```

### STEP 4 — RED TEAM (if security-relevant)

```
├─ Run Red Team Protocol (see § "Red Team Attack Vectors")
├─ Critical/High → fix immediately → re-verify (Step 3)
├─ Medium → fix or create tracked follow-up task
├─ Low → create tracked follow-up task
└─ CHECKPOINT: save state (task_step=4, next_action="UAT")
```

### STEP 5 — UAT (Medium/Large only; Trivial/Small/Hotfix skip)

```
├─ [Level 1] Show user result → ask "Does this feature meet your expectations?"
│   ├─ Approves → Step 6
│   ├─ Changes → loop to Step 2 with feedback → re-verify Step 3 → return
│   └─ Max 3 revision loops; then commit current + follow-up task
├─ [Level 2] Log summary in PROJECT-STATUS.md → continue silently → defer to Sprint Review SR-6
└─ [Level 3/4] Auto-skip → log to docs/UAT-DEFERRED.md → continue → user reviews at Phase 4.6
```

### STEP 6 — REVIEW (scoped by classification, on branch diff, BEFORE PR creation)

```
├─ Agent selection by classification (see Review Agent Matrix below):
│   ├─ [Trivial]: SKIP Step 6 entirely (single-agent review in Step 7 PR)
│   ├─ [Small]: 3 agents (code-reviewer + silent-failure-hunter + pr-test-analyzer)
│   ├─ [Medium]: agents selected by task type (see Review Agent Matrix)
│   ├─ [Large]: all 6 agents + security-reviewer if applicable
│   └─ [Hotfix]: SKIP Step 6 entirely
├─ /superpowers:requesting-code-review (prepare context: key changes, risk areas)
├─ /pr-review-toolkit:review-pr (selected agents — reviews current branch diff vs main):
│   ├─ code-reviewer: bugs, logic errors, quality [ALWAYS when Step 6 runs]
│   ├─ silent-failure-hunter: error handling, fallback behavior
│   ├─ code-simplifier: unnecessary complexity
│   ├─ comment-analyzer: comment accuracy, tech debt
│   ├─ pr-test-analyzer: test coverage gaps
│   └─ type-design-analyzer: type design quality
├─ everything-claude-code:security-reviewer agent (if auth/input/API — deeper post-impl review)
├─ /superpowers:receiving-code-review (process feedback systematically)
├─ Blocking findings → auto-fix → re-verify Step 3 (max 2 fix rounds)
├─ After 2 rounds:
│   ├─ Medium/Low → commit documented + follow-up tasks → Step 7
│   └─ Critical/High → User Escalation → accept risk (ADR + issue) OR fix (1 more reset, then DEFER/DECOMPOSE)
└─ Architecturally unfixable → follow-up task + ADR + User Escalation
→ CHECKPOINT-B
```

### Review Agent Matrix

Agent selection for Step 6, by classification and task type:

**Small** (all task types): code-reviewer + silent-failure-hunter + pr-test-analyzer (fixed 3 agents).

**Medium** (by task type):

| Task Type | Required Agents | Optional Agents |
|-----------|----------------|-----------------|
| Pure logic/algorithm | code-reviewer, pr-test-analyzer | type-design-analyzer |
| UI component | code-reviewer, code-simplifier | comment-analyzer |
| API/DB | code-reviewer, silent-failure-hunter, security-reviewer | type-design-analyzer |
| Auth/security | code-reviewer, silent-failure-hunter, security-reviewer | all others |
| Refactor/cleanup | code-reviewer, code-simplifier, pr-test-analyzer | — |
| Config/infra | code-reviewer | pr-test-analyzer |

**code-reviewer** is always required when Step 6 runs. Level 4 (Maintenance): max 2 agents (code-reviewer + 1 most relevant).

### STEP 7 — COMMIT & MERGE

```
├─ /commit-commands:commit-push-pr: commit + push + create PR
├─ Poll CI status: GitHub MCP pull_request_read (30s interval, max 10min)
│   ├─ Checks pass + no conflicts → proceed to merge
│   ├─ Checks fail → Self-Healing L1 → fix → re-push → re-check
│   └─ Timeout (10min) → warn user + proceed (checks may be slow)
├─ /superpowers:finishing-a-development-branch: merge PR to main
├─ Post-merge regression check: run full test suite on main
├─ If regression:
│   ├─ Auto-revert merge (git revert)
│   ├─ Re-open task in Task Master
│   ├─ Self-Healing L2: /superpowers:systematic-debugging
│   ├─ After fix → return to Step 3 (same task)
│   └─ Max 2 revert-fix-remerge cycles; 3rd attempt → DECOMPOSE or DEFER
└─ /commit-commands:clean_gone: cleanup branches
```

### STEP 8 — CLOSE

```
├─ Task Master: set_task_status → done (or update_subtask)
├─ Update TRACEABILITY.md: mark REQ status (COMPLETE/PARTIAL) with evidence
├─ GitHub MCP issue_write: issues for deferred findings
├─ Display ASCII progress tree
├─ Update PROJECT-STATUS.md
└─ → CHECKPOINT-C: task_step=8, next_action="NEXT_TASK"
```

### STEP 9 — NEXT (Sprint Boundary; Medium/Large only — Trivial/Small/Hotfix auto-continue)

```
├─ [Level 1] Ask user: "continue"=STEP 1 / "pause"=stop / describe change=update Task Master
├─ [Level 2] Check "Tasks in Current Sprint" in PROJECT-STATUS.md:
│   ├─ Next task in SAME Sprint → STEP 1
│   └─ DIFFERENT Sprint or no tasks → Sprint Review → pause for approval → STEP 1
├─ [Level 3/4] Auto-continue always. Sprint Review steps still run at boundaries (no pause).
└─ No tasks + all Sprints done → Phase 3→4 transition
```

### Hotfix Fast Track

For production emergencies requiring immediate fix. **Conditions**: user explicitly marks as hotfix + change ≤2 files.

```
├─ STEP 1: next_task/get_task → classify as Hotfix → create hotfix/ branch
│   └─ Skip: Step 0 (init), Step 4 (Red Team), Step 5 (UAT), Step 6 (Review), Step 9 (boundary)
├─ STEP 2: Direct fix (TDD optional — test after fix is acceptable for hotfix)
│   → CHECKPOINT-A
├─ STEP 3: Verify L1 (static) + L2 (unit test) + L7 (security) ONLY
│   └─ Failure → Self-Healing L1 only (max 2 attempts); L1 fail → User Escalation immediately
├─ STEP 7: commit-push-pr → CI → merge (expedited)
├─ STEP 8: close + update status
│   → CHECKPOINT-C
└─ Post-hotfix: create follow-up task for full test coverage + review (tracked in next Sprint)
```

## Verification Pipeline Details

> **Full content**: `~/.claude/workflows/verification.md`

8-layer pipeline with L4b sub-layer (L1 Static → L2 Unit → L3 Integration → L4 E2E → L4b Acceptance → L5 Visual → L6 Performance → L7 Security → L8 Accessibility) with fail-fast per layer and parallel optimization.

## Verification Layer Applicability Matrix

> **Full content**: `~/.claude/workflows/verification.md` § "Applicability Matrix"

## Red Team Attack Vectors

> **Full content**: `~/.claude/workflows/security.md` § "Red Team Attack Vectors"

**Trigger**: Before PR merge for features involving user input, auth, authz, data processing, or external APIs.

**Categories**: 1-Input Validation [ALWAYS], 2-Auth/AuthZ [if Has Auth], 3-Business Logic [ALWAYS], 4-Error Disclosure [ALWAYS], 5-Payment Security [if Has Payment].

**Severity**: Critical/High → fix before merge. Medium → fix or track. Low → track.

## Self-Healing Protocol Details

> **Full content**: `~/.claude/workflows/self-healing.md`

L1 Auto-Fix (3) → L2 Investigate (2) → L3 Rollback (1) → L4 User Escalation (terminal). Each level independent. Includes Error Recovery Decision Matrix and Closed-Loop Quality Flow.

### Error Recovery Decision Matrix

> **Full content**: `~/.claude/workflows/self-healing.md` § "Error Recovery Decision Matrix"

## Quality Gates Details

> **Full content**: `~/.claude/workflows/quality-gates.md`

Per-Sprint Gate, Pre-Launch Gate (Technical + Requirements + Production + Rollback), Post-Launch Gate, Phase 4.6 UAT deferred consumption.

## Sprint Review Details

> **Full content**: `~/.claude/workflows/sprint-review.md`

Scaling (Mini/Standard/Large), SR-1 to SR-7 detailed steps. Level 4 Maintenance rules. Loop-breaker rules.

## Parallel Execution Strategy & State Tracking

> **Full content**: `~/.claude/workflows/parallel.md`

**Summary**: Identify independent tasks → validate no shared files/DB/API → subagents on separate branches → sequential merge with full test suite between each → post-merge UAT + review on combined diff. Any conflict → immediate sequential fallback.

Load `~/.claude/workflows/parallel.md` when executing 2+ tasks in parallel.

## Post-Deploy Monitoring & Rollback

After EVERY deployment:

```
STEP 1 — Smoke Test (immediate):
  Playwright MCP: app loads (HTTP 200) + critical user flows
  Chrome DevTools MCP: 0 console errors + 0 failed network requests

STEP 2 — Performance Baseline:
  Chrome DevTools trace → compare with pre-deploy; flag >10% regression

STEP 3 — Error Monitoring (Production only):
  /vercel:logs (ERROR/FATAL only)
  Supabase MCP get_logs (DB errors, slow queries, RLS violations)
  Stripe webhook health (if Payment): trigger test event → verify delivery
  Rollback trigger: 3+ ERROR in 5 min, OR any FATAL, OR 5xx rate >5%

STEP 4 — Rollback (if needed):
  Vercel: redeploy previous deployment
  DB: corrective migration (forward-only)
  Create Critical investigation task
  Self-Healing L2 + ADR
```

## Incident Response Plan

> **Full content**: `~/.claude/workflows/security.md` § "Incident Response Plan"

Document in `docs/INCIDENT-RESPONSE.md` before Production deploy. Covers: Discovery → Containment → Assessment → Notification → Remediation → Post-mortem.

## Rollback Drill

Before Production deploy, on Preview:

```
1. Deploy to Preview → Playwright smoke test
2. Rollback: Vercel redeploy previous → smoke test on rolled-back version
3. If DB migration: test corrective migration on Supabase branch → verify data integrity
4. Redeploy current → verify works after round-trip
5. Record in PROJECT-STATUS.md: timestamp, result (PASS/FAIL)
6. BLOCK Production deploy until drill PASSES
```

## User Journey Checklist

### Journey 1 — New User Onboarding
Landing → Sign up → Verification → First-time setup → Core feature. Test: new user reaches value.

### Journey 2 — Returning User
Login → Dashboard → Resume work → Logout. Test: data loads, state persists.

### Journey 3 — Error Recovery
Network error → retry → success. Invalid input → error → correction → success. Session expiry → re-auth → return. 404 → navigation back.

### Journey 4 — Edge Cases
Empty states. Max data/text. Rapid clicks/duplicate submissions. Back button, refresh mid-action, multiple tabs.

### Journey 5 — Admin/Power User (if applicable)
Admin panel → user management → role changes. Data export/import. Settings propagation.

### Journey 6 — Payment Flow (if Has Payment)
Checkout → payment → confirmation. Subscription upgrade/downgrade/cancel. Failed payment → retry. Webhook state sync. Double-click pay (single charge).

**Per-Sprint**: Journeys 1-4. **Pre-Launch**: ALL journeys. **New flows**: add to checklist per Sprint.

## Ralph Loop Prompt Template

```
You are iteratively improving: [task title]

## Acceptance Criteria (from Task Master)
[paste from get_task]

## Constraints
- Follow TDD: all tests must pass before claiming done
- [If UI]: follow design system in system.md
- [If DB/API]: ensure migrations + RLS + types correct
- [If Auth/Security]: OWASP guidelines
- [If Payment]: Stripe.js tokenization, webhook signatures, idempotency, server-side amounts

## Iteration Rules
- Each iteration: review previous → identify weakest area → improve → test
- ONE improvement per iteration
- Fix broken tests before next improvement

## Completion
When ALL criteria met + tests pass + quality satisfactory:
<promise>TASK COMPLETE</promise>
If no further meaningful improvements possible, output promise anyway.
```

## Skill Initialization Registry

Track flags in `docs/PROJECT-STATUS.md`: `- [x] [Flag Name]: initialized [date]`

| Flag | Set By | Check Before | Frequency |
|---|---|---|---|
| Standards Baseline | `/everything-claude-code:coding-standards` | Per-Task Step 0 | Per Sprint (reset at start) |
| Review Methodology | `/code-review-excellence` | Per-Task Step 0 | Once per project |
| Design System | `/design-engineer:init` | Step 2 (UI tasks) | Once per project |
| Hookify Guardrails | `/hookify:hookify` + `/hookify:writing-rules` | Phase 0 | Once per project |
| Automation Recs | `/claude-code-setup:claude-automation-recommender` | Phase 0 | Once per project |
| Supabase Linked | Supabase MCP `get_project_url` | Phase 0 (if Supabase) | Once per project |
| TypeScript Types | Supabase MCP `generate_typescript_types` | After migrations | After each migration |
| Stripe Configured | Stripe MCP + CLI verified | Phase 0 (if Payment) | Once per project |

## Phase 5 Protocol

When entering Phase 5 (post-launch evolution):

```
1. Feature Request Intake:
   /feature-dev:feature-dev → code-explorer agent → code-architect agent → feature spec

2. Task Planning:
   Task Master create tasks (expand_task if complex) → validate deps → Sprint plan

3. Execution:
   Per-Task Cycle Steps 0-8 exactly as Phase 3

4. Selective Phase 4 Re-entry:
   KEEP: 4.1 Pre-Launch Gate, 4.2 Git Cleanup, 4.3.0b DB Migration, 4.3.1-4.3.3 Deploy
   KEEP: 4.4 Smoke Test, 4.6 Final UAT
   CONDITIONAL: 4.5 Monitoring, 4.5b CI/CD, 4.5c Backup (if new features need them)
   SKIP: 4.3.0a Platform Binding, 4.7/4.8 Launch Checklist/Report
```

## Traceability Matrix Details

### Format

```
## Requirement → Task Mapping
| PRD Req ID | Requirement Summary | Task IDs | Status |
|---|---|---|---|
| REQ-001 | User registration | task-3, task-4 | ✅ COMPLETE |
| REQ-002 | OAuth login | task-5 | 🔄 IN PROGRESS |
| REQ-003 | RBAC | task-8, task-9 | ⏳ PENDING |
| REQ-004 | Data export | — | ❌ UNMAPPED |

## Orphan Check
- Tasks without PRD mapping: [list — investigate; infra/corrective/hotfix tasks are exempt]
- PRD requirements without tasks: [list — must address before Phase 3→4]
```

### REQ ID Generation

Extract from PRD structure: each user story, feature heading, or numbered requirement → `REQ-NNN`. If PRD has its own IDs, use those.

### Drift Detection Rules

- UNMAPPED → auto-create task + GitHub issue
- Orphan task → map to REQ or flag as scope creep (infra/corrective/self-healing/hotfix exempt)
- Task DONE but REQ not COMPLETE → investigate partial implementation
- Unimplementable → user decision → DEFERRED + GitHub issue

## Checkpoint Format Template

Write to `docs/PROJECT-STATUS.md` at CHECKPOINT-A, CHECKPOINT-B, CHECKPOINT-C, and before risky operations:

```
## Last Checkpoint
- Timestamp: [ISO]
- Git SHA: [HEAD SHA]
- Branch: [branch name]
- Task ID: [current task ID]
- Task Step: [step 0-9]
- Healing Attempts Used: [L1: N/3, L2: N/2, L3: N/1]
- Pending Changes: [files or "none"]
- Next Action: [exact next step + tool/skill name]
- Recovery Command: [git command to restore state]
- External Op In Progress: [vercel_deploy | supabase_migration | none]
- Tasks JSON Hash: [SHA-256 of tasks.json]
```

---

## Recovery Protocol Details

On session start with checkpoint:

```
1. Read checkpoint from PROJECT-STATUS.md
2. Compare HEAD SHA with checkpoint.git_sha
3. SHA matches → resume from checkpoint.next_action
4. SHA diverges:
   a. Show: "State inconsistency detected: expected [SHA], actual [HEAD]"
   b. Offer: "Restore from checkpoint" vs "Continue from current state"
   c. Restore → git checkout [SHA] → resume
   d. Continue → update checkpoint → resume
5. external_op_in_progress != none → verify external state first
6. Mid-cycle task_step → resume from that step
7. No checkpoint → start fresh from Pre-flight
8. Corrupted checkpoint:
   a. Reconstruct from git log + Task Master get_tasks
   b. Find last commit with checkpoint-related changes
   c. Rebuild checkpoint
   d. Both inconsistent → User Escalation
```

## Idempotency Rules

Every step MUST be safe to re-run:

- **Git branch**: `git branch --list [name]` before creating
- **PR**: `gh pr list --head [branch]` before creating
- **DB migrations**: versioned (inherently idempotent)
- **Supabase branch**: `list_branches` before `create_branch`
- **Deploy**: Preview first, verify, then Production
- **Task status**: `get_task` check before `set_task_status`
- **File edits**: use Edit (not Write) for existing files
- **npm install**: safe to re-run (lockfile)
- **GitHub issues**: `search_issues` by title before `issue_write`
- **TRACEABILITY.md**: check current status before overwriting (don't regress COMPLETE → PENDING)
- **Corrective tasks**: `get_tasks` search before creating
- **Stripe products/prices** (if Payment): `list_products`/`list_prices` before creating
- **Stripe checkout**: use idempotency key header

## Progress Tree Template

```
Project: [name]  |  Level: [1/2/3]  |  Sprint: [N]  |  UI: [yes/no]
══════════════════════════════════════════════════════════════════════
Phase 0 — Foundation      ████████████████████ 100% ✅
Phase 1 — BMAD            ████████████████████ 100% ✅
Phase 2 — Task Master     ████████████████████ 100% ✅
Phase 3 — Execution       ████████████░░░░░░░░  60% 🔄
  ├─ Sprint 1             ████████████████████ 100% ✅ (8/8)
  ├─ Sprint 2             ████████░░░░░░░░░░░░  40% 🔄 (4/10)
  │   ├─ Task 2.5 [desc]  ██████████░░░░░░░░░░ STEP 3 🔄
  │   └─ Tasks 2.6–2.10   ░░░░░░░░░░░░░░░░░░░░ PENDING ⏳
  └─ Sprint 3             ░░░░░░░░░░░░░░░░░░░░   0% ⏳
Phase 4 — Launch          ░░░░░░░░░░░░░░░░░░░░   0% ⏳
══════════════════════════════════════════════════════════════════════
Velocity: 8/sprint | Healing: 3×L1 1×L2 | Coverage: 85%
```

Collapse completed Sprints. Show current + next only.

## External Reference Pointers

Load these files on demand — do NOT read at session start.

| Topic | File | Load When |
|-------|------|-----------|
| GDPR, Secret Rotation, HTTP Security Headers | `~/.claude/workflows/security.md` | Deploy checks, compliance, security tasks |
| Red Team Attack Vectors (full) | `~/.claude/workflows/security.md` | Step 4 (Red Team) |
| Incident Response Plan (full) | `~/.claude/workflows/security.md` | Pre-launch gate, production incidents |
| Stripe MCP/CLI, Webhook Events, PCI DSS | `~/.claude/workflows/stripe.md` | Payment tasks (Has Payment = yes) |
| Parallel Execution (full) | `~/.claude/workflows/parallel.md` | 2+ independent tasks |
| Verification Pipeline, Applicability Matrix | `~/.claude/workflows/verification.md` | Verification (STEP 3) |
| Self-Healing Protocol, Error Recovery Matrix | `~/.claude/workflows/self-healing.md` | Any error |
| Quality Gates (Per-Sprint/Pre-Launch/Post-Launch) | `~/.claude/workflows/quality-gates.md` | Sprint Review, Phase 4 |
| Sprint Review (SR-1 to SR-7) | `~/.claude/workflows/sprint-review.md` | Sprint boundaries |
| Module Health Scan | `~/.claude/workflows/module-health.md` | Sprint Review SR-2 (≥3 modules) |
