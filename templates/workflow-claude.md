<!-- WORKFLOW-TEMPLATE-START v1.4.1
  CHANGELOG:
  v1.4.1 (2026-02-04): Fix Sprint Review table (Level 1 missing "no SR-6"), add .claude/ to .gitignore template, fix cross-reference direction, add Stripe config security warning
  v1.4 (2026-02-04): Add template version check to Pre-flight (3b), clarify Stripe MCP as conditional (Has Payment), fix Pre-flight count to 14
  v1.3 (2026-02-04): Compress to routing doc (~150 lines), expand Instant Resume, add Sandbox note, add Ralph→subtask clarification, add Size×Level Sprint Review lookup
  v1.2 (2026-02-04): Add Module Health Scan (per-module automatic evolution at Sprint Review SR-2)
  v1.1 (2026-02-04): Sync STEP 0-9 numbering, split reference docs to workflows/, add Level 4 description, statusline script extraction
  v1.0: Initial version
-->

# Three-Tool Workflow: BMAD + Task Master + Superpowers

## Tool Roles

> **Team role simulation**: This workflow replaces a full 15-person team (PM, PO, Architect, UX, Frontend/Backend Dev, DBA, QA, Security, DevOps, Scrum Master, Code Reviewer, Performance Engineer, Tech Writer, Release Manager). Full role->tool mapping: `~/.claude/WORKFLOW-REFERENCE.md` § "Team Role Simulation".

- **BMAD** = Brain: Strategic planning, PRD generation, architecture design, UX design
- **Task Master** = Manager: Task decomposition, dependency tracking, progress monitoring, velocity
- **Superpowers** = Discipline: TDD, debugging, code review, verification, git operations

## Automation Levels

| Level | Name | Behavior |
|-------|------|----------|
| 1 | Interactive | Every step asks user. UAT per task. Sprint boundary pauses. |
| 2 | Semi-Auto | Autonomous within sprints. Pauses at sprint boundaries for user review. UAT deferred to Sprint Review. |
| 3 | Full-Auto | Autonomous across sprints. Only pauses on L4 escalation or >50% tasks blocked. UAT deferred to Phase 4.6. |
| 4 | Maintenance | Phase 5 only. Simplified Sprint Review (skip SR-2/SR-3). Review 2 agents only. Red Team only for security tasks. |

Set during Phase 0 in `docs/PROJECT-STATUS.md`. Level 4 activation: user explicitly sets in Phase 5, or auto-suggest when last 3 sprints had 0 L2+ self-healing events.

## Conflict Resolution (Core Rules)

Top 5 most critical routing rules. **Full table (99 entries): `~/.claude/WORKFLOW-REFERENCE.md` § "Full Conflict Resolution Table".**

| Capability | USE THIS | DO NOT USE |
|---|---|---|
| Planning & PRD | BMAD: `/bmad-bmm-create-prd` + `/bmad-bmm-create-architecture` | ~~Superpowers writing-plans~~ |
| Task decomposition | Task Master `parse_prd` / `expand_task` | ~~BMAD Scrum Master~~ |
| Code implementation | Superpowers TDD workflow | ~~BMAD Developer Agent~~ |
| Code review | `/pr-review-toolkit:review-pr` + `/superpowers:receiving-code-review` | ~~BMAD code-review, everything-claude-code:code-reviewer, superpowers:code-reviewer, feature-dev:code-reviewer~~ |
| Git commit/PR/push | `/commit-commands:commit-push-pr` | ~~manual git push~~ |

**Full top-20 table and 99-rule reference**: `~/.claude/WORKFLOW-REFERENCE.md` § "Full Conflict Resolution Table".

## Task Complexity Classification

Every task is classified at STEP 1 (PLAN). Classification determines which steps run and at what depth.

| Level | Criteria | Pipeline |
|-------|----------|----------|
| **Trivial** | <=1 file, no logic change (typo, CSS tweak, config value) | STEP 1->2->3(L1+L2 only)->7->8. Skip STEP 0,4,5,6,9. Single-agent review in STEP 7 PR. |
| **Small** | 1-2 files, single concern | STEP 1->2->3(L1+L2+L4b)->6(3 agents)->7->8. Skip STEP 4,5. |
| **Medium** | 3-5 files, standard complexity | Full pipeline STEP 0-9. |
| **Large** | >5 files or multi-concern | Full pipeline + mandatory `expand_task` decomposition before STEP 2. |
| **Hotfix** | Production emergency, <=2 files, user-marked | STEP 1->2(direct fix, TDD optional)->3(L1+L2+L7 only)->7->8. Skip STEP 0,4,5,6,9. |

Classification is recorded in the task's CHECKPOINT and can be overridden by the user.

**Note**: After `expand_task` for Large tasks, each subtask enters the Per-Task Cycle independently. The Ralph Loop / TDD decision at STEP 2 is made per-subtask based on its individual characteristics, not the original Large task.

## Project Lifecycle & Transition Gates

| Phase | Name | Lead | Gate to Next |
|-------|------|------|--------------|
| 0 | Foundation | `/new-project` | Repo + git + npm test + Task Master + BMAD `_bmad/` + CLAUDE.md + CI + platform links (if specified) |
| 1 | BMAD | BMAD agents | product-brief + PRD + architecture + user-approved quality gate + ADRs |
| 2 | Task Decomposition | Task Master | `parse_prd` done + tasks.json + no circular deps + TRACEABILITY.md (0 UNMAPPED) + user-approved sprint plan |
| 3 | Execution | Superpowers | ALL tasks done/DEFERRED + ALL sprint gates + no open Critical/High + PRD Completeness |
| 4 | Launch | Deploy pipeline | Pre-launch gate ALL pass + deployed + smoke tests + monitoring + UAT approved |
| 5 | Evolution | Re-enter 3+4 | Details: `~/.claude/WORKFLOW-REFERENCE.md` § "Phase 5 Protocol" |

## State Tracking & Session Resilience

Every project has `docs/PROJECT-STATUS.md` tracking: current phase/step, Automation Level, config flags (Has UI, DB Backend, Has Auth, Has Payment), skill init flags, sprint progress, **Tasks in Current Sprint** (task ID list), checkpoint, velocity metrics, self-healing log.

### Instant Resume & Recovery Modes

**Instant Resume** (fastest, 3 checks): If last session ended cleanly (next_action in {NEXT_TASK, SPRINT_REVIEW, CLOSE, AWAIT_USER, INIT}) + no .claude-lock conflict + PROJECT-STATUS.md exists with clear next_action + `git log -1` SHA matches checkpoint -> run only checks 0, 1, 5 + 10-12.

**Quick Recovery** (7 checks): Clean tree + next_action valid -> run checks 0-5 + 10-12. External Edit Guard: tasks.json SHA differs -> force check 6.

**Full Pre-flight** (14 checks, numbered 0-12 + 3b): All checks including git status, Task Master consistency, npm test, merge conflicts, orphan branches, template version check. Details: `~/.claude/WORKFLOW-REFERENCE.md` § "Pre-flight Checklist Details".

**Failure triage**: Checks 4/8 -> L1 auto-fix. Check 7 -> test fail=L1, framework broken=report. Checks 5/6/9 -> L2. Check 1 missing -> reconstruct. Pre-flight repair budget: max 5 attempts.

### Checkpoint Protocol

Write CHECKPOINT to PROJECT-STATUS.md at **3 points per task**: CHECKPOINT-A (after Step 2), CHECKPOINT-B (after Step 6 / before Step 7), CHECKPOINT-C (after Step 8). Additionally before risky operations.

Format & valid `next_action` values: `~/.claude/WORKFLOW-REFERENCE.md` § "Checkpoint Format Template".

### Branch Naming & Idempotency

Branch: `{type}/task-{id}-{short-desc}` (feat|fix|refactor|chore|hotfix). Every step MUST be safe to re-run. Full idempotency rules: `~/.claude/WORKFLOW-REFERENCE.md` § "Idempotency Rules".

## PRD Requirement Traceability

Bidirectional mapping in `docs/TRACEABILITY.md`: PRD requirement <-> Task Master tasks. Created at Phase 2->3. Statuses: COMPLETE | PARTIAL | IN PROGRESS | PENDING | UNMAPPED | DEFERRED | DEVIATED. Rules: No requirement silently dropped. UNMAPPED -> auto-create task. Orphan exemptions: infrastructure, corrective, self-healing, hotfix. Details: `~/.claude/WORKFLOW-REFERENCE.md` § "Traceability Matrix Details".

## Per-Task Execution Cycle

**Step Mapping**:
| STEP | Activity |
|------|----------|
| 0 | Standards + Review Methodology init (once per Sprint) |
| 1 | Get next task + classify + create branch |
| 2 | Implement (TDD / Ralph Loop) |
| 3 | Verify (8-layer pipeline) + alignment checks |
| 4 | Red Team (if security-relevant) |
| 5 | UAT (per Automation Level) |
| 6 | Code Review (multi-agent, before PR) |
| 7 | Commit + Push + PR + CI + Merge |
| 8 | Close + update status |
| 9 | Sprint boundary check |

**Classification Quick-Path**:
| Classification | Steps Run |
|----------------|-----------|
| Trivial | 1 -> 2 -> 3(L1+L2) -> 7 -> 8 |
| Small | 1 -> 2 -> 3(L1+L2+L4b) -> 6(3 agents) -> 7 -> 8 |
| Medium | Full 0-9 |
| Large | Full 0-9 + expand_task before STEP 2 |
| Hotfix | 1 -> 2 -> 3(L1+L2+L7) -> 7 -> 8 |

**Detailed sub-steps**: `~/.claude/commands/phase3-execution.md` and `~/.claude/WORKFLOW-REFERENCE.md` § "Per-Task Cycle Details".

**On ANY error**: Self-Healing Protocol. Never silently continue past failure.

### Stall Guard

Ralph Loop max 15 iterations -> Self-Healing L1->L4 -> Task escape (mark blocked, continue next) -> Sprint escape (>50% blocked -> pause for user).

## Self-Healing Protocol

| Level | Budget | Action | After Fix |
|-------|--------|--------|-----------|
| L1 Auto-Fix | 3 | eslint --fix, build-error-resolver, targeted test fix | Re-run failed layer only |
| L2 Investigate | 2 | systematic-debugging, git diff, Context7 docs | Re-run FULL pipeline |
| L3 Rollback | 1 | git stash + rollback to checkpoint + minimal alternative + ADR | Re-run FULL pipeline |
| L4 Escalation | terminal | Diagnostic report -> ask user | Fresh start from L1 |

**Meta-limit**: Max 3 L4 per task -> DEFER or DECOMPOSE. Details: `~/.claude/workflows/self-healing.md`.

## Quality Gates

### Per-Task Gate (before Step 7 commit)

- [ ] Verification layers pass (per `~/.claude/workflows/verification.md`)
- [ ] ALL acceptance criteria PASS with evidence
- [ ] No Critical/High security findings (exception: user-approved deferral w/ ADR)
- [ ] Code review: no blocking issues
- [ ] PRD + architecture alignment verified
- [ ] TRACEABILITY.md updated

Per-Sprint / Pre-Launch / Post-Launch gates: `~/.claude/workflows/quality-gates.md`.

## Sprint Review

At each Sprint end. Steps scaled by Sprint Size x Automation Level:

| | Level 1 | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|
| **Mini** (<=3 tasks) | SR-1(trace),4,5(summary),7 | SR-1(trace),4,5(summary),7 | SR-1(trace),4,5(summary),7 | SR-1(trace),4,5(summary),7 |
| **Standard** (4-8) | SR-1~7 (no SR-6) | SR-1~7 + SR-6 user demo | SR-1~7 (no pause) | Mini rules |
| **Large** (>8) | SR-1~7 + deep audit (no SR-6) | SR-1~7 + SR-6 + deep audit | SR-1~7 + deep audit (no pause) | Mini rules |

SR-6 (User Demo) only runs at Level 2 Standard/Large sprints. Level 4 always uses Mini rules regardless of size.

Loop-breaker: corrective tasks don't trigger new Sprint Review. Max 2 corrections/Sprint. Details: `~/.claude/workflows/sprint-review.md`.

## Invariant Checks (Silent Auto-Verification)

Violations -> Self-Healing L1 auto-trigger + log.

**Before git commit**: No .env/credentials/node_modules/dist staged. No files > 1MB. No SERVICE_ROLE in frontend. No Stripe secret keys in source (if Has Payment). Conventional commit message.

**Before deploy**: npm run build + tsc + eslint pass. npm audit clean. Env vars verified. No public source maps. RLS on all public tables (if Supabase). Correct Stripe key mode (if Has Payment).

**Before task complete**: PR merged + branch cleaned + Task Master updated + PROJECT-STATUS.md current.

**Before refactoring task complete** (additional): Test count unchanged + pass rate unchanged + coverage >= pre-refactoring + no out-of-scope file changes + affected PRD REQs still COMPLETE. Details: `~/.claude/workflows/module-health.md` § "Drift Prevention".

**Before session end / compaction**: CHECKPOINT current + tasks documented + git tree clean + metrics updated.

## Sandbox Compatibility

Some workflow tools bypass the Claude Code sandbox: MCP servers (GitHub, Supabase, Playwright, Chrome DevTools, Context7, Task Master) and Skills make network/filesystem calls outside sandbox restrictions. Stripe MCP is conditional — install the plugin during Phase 0 only when `Has Payment = yes`. This is by design — the workflow requires external service integration. If a sandbox restriction blocks an MCP call, use the CLI fallback chain in `~/.claude/WORKFLOW-REFERENCE.md` § "Recovery Protocol Details".

## Parallel Execution

When 2+ independent tasks: identify -> validate independence (same file/DB/API -> force sequential) -> subagents on separate branches -> sequential merge with full test suite between each. Details: `~/.claude/WORKFLOW-REFERENCE.md` § "Parallel Execution Strategy".

## Context Management

- `/everything-claude-code:strategic-compact` after each sprint or context > 60%
- Before compaction: ALWAYS write CHECKPOINT to PROJECT-STATUS.md
- Persistent memory: PROJECT-STATUS.md + tasks.json + git history + ADRs

### Modular Reference Files (load on demand)

| File | Content | Load When |
|------|---------|-----------|
| `~/.claude/workflows/security.md` | Red Team, GDPR, HTTP headers, secret rotation | Security tasks, Red Team (Step 4), deploy |
| `~/.claude/workflows/stripe.md` | Stripe MCP/CLI, PCI checklist | Payment tasks |
| `~/.claude/workflows/parallel.md` | Parallel execution strategy | Parallel tasks |
| `~/.claude/workflows/verification.md` | 8-layer pipeline, applicability matrix | Verification (STEP 3) |
| `~/.claude/workflows/self-healing.md` | Escalation chain, error recovery matrix | Any error |
| `~/.claude/workflows/quality-gates.md` | Per-Sprint/Pre-Launch/Post-Launch gates | Sprint Review, Phase 4 |
| `~/.claude/workflows/sprint-review.md` | SR-1 to SR-7 detailed steps | Sprint boundaries |
| `~/.claude/workflows/module-health.md` | Per-module health metrics, scoring | Sprint Review SR-2 |

## Always Show Progress

After each task: ASCII progress tree (phases + sprint tasks + velocity). Template: `~/.claude/WORKFLOW-REFERENCE.md` § "Progress Tree Template".

<!-- WORKFLOW-TEMPLATE-END -->

## Project-Specific Additions

<!-- Add project-specific rules, patterns, and conventions below this line -->
