# Phase 3: Implementation (Task Master Dispatches, Superpowers Enforces)

> Continues after `/new-project` Phase 2 is complete.
> Status tracking: `docs/PROJECT-STATUS.md`
> Tool ownership: see project CLAUDE.md § "Conflict Resolution"

> Task Master manages WHAT to do next. Superpowers ensures HOW it's done right.
> BMAD does NOT participate in implementation.

---

### Single Task Execution Loop

> **Execution order note**: For the first Medium/Large task in each Sprint, run STEP 0 (initialize coding standards) first, then enter STEP 1 to begin the task loop. Subsequent tasks skip STEP 0. Trivial/Hotfix tasks always skip STEP 0. STEP 1 is listed first in this file because it is the entry point for every task.

Repeat for each task until all tasks are complete:

#### STEP 1 — PLAN + CLASSIFY (Get Next Task, Classify & Create Branch)
- Ask Task Master for the next recommended task: `next_task` → `get_task` (read full details + dependencies + acceptance criteria)
- **CLASSIFY task complexity** (per project CLAUDE.md § "Task Complexity Classification"):
  - **Trivial**: ≤1 file, no logic change (typo, CSS tweak, config value) → STEP 2→3(L1+L2 only)→7→8. Skip Steps 0, 4, 5, 6, 9.
  - **Small**: 1-2 files, single concern → STEP 2→3(L1+L2+L4b)→6(3 agents)→7→8. Skip Steps 4, 5.
  - **Medium**: 3-5 files, standard complexity → Full pipeline STEP 0-9.
  - **Large**: >5 files or multi-concern → mandatory `expand_task` decomposition + `feature-dev:code-explorer` agent (understand codebase) + `feature-dev:code-architect` agent (design approach) BEFORE STEP 2. Full pipeline.
    - **Note**: After `expand_task`, each subtask enters the Per-Task Cycle independently. The Ralph Loop / TDD decision at STEP 2 is made per-subtask based on its individual characteristics, not the original Large task.
  - **Hotfix**: Production emergency, ≤2 files, user-marked → STEP 2(direct fix)→3(L1+L2+L7 only)→7→8. Skip Steps 0, 4, 5, 6, 9.
  - Record classification in CHECKPOINT
- If task involves unfamiliar library: Context7 MCP `resolve-library-id` + `query-docs` for documentation
- Create a feature branch for this task using `/superpowers:using-git-worktrees` skill (preferred for isolation)
  - Branch naming convention: `{type}/task-{id}-{short-desc}` where type = `feat|fix|refactor|chore|hotfix`
  - Example: `feat/task-3-user-auth`, `fix/task-12-login-crash`
  - Or simple branch: `git checkout -b feat/task-<task-id>-<short-description>`
- Display current progress:

```
Project: [Project Name]
========================================
Sprint 1: Foundation
  ✅ 1. Project setup
  ✅ 2. Database schema
  🔄 3. Authentication        ← CURRENT [branch: feat/task-3-user-auth]
  ⬜ 4. Base UI components
Sprint 2: Core Features
  ⬜ 5. Feature A
  ⬜ 6. Feature B
========================================
Progress: ██████░░░░░░░░░░░░░░ 30% (6/20)
Current:  Task 3 - Authentication
Branch:   feat/task-3-user-auth
Next up:  Task 4 - Base UI components
========================================
```

#### STEP 0 — INIT (Standards Baseline, once per Sprint)

> Skip for Trivial/Hotfix tasks.

**Standards Baseline** (once per Sprint, at first task):
- Check `docs/PROJECT-STATUS.md` → Phase 3 → "Standards Baseline Initialized"
- If "no" → invoke `/everything-claude-code:coding-standards` to load universal coding standards, then set field to "yes"
- If "yes" → skip (already loaded this Sprint)
- Reset to "no" at the start of each new Sprint

**Review Methodology** (once per project, at first Sprint):
- Check `docs/PROJECT-STATUS.md` → Phase 3 → "Review Methodology Initialized"
- If "no" → invoke `/code-review-excellence` to load review standards (used in STEP 6), then set field to "yes"
- If "yes" → skip (already loaded for this project)

#### STEP 2 — IMPLEMENT (TDD / Ralph Loop)

**Determine Execution Mode** (per task):

| Condition | Mode | Rationale |
|-----------|------|-----------|
| Task has `[ralph]` tag in Task Master description | Ralph Loop | Explicitly marked for iterative refinement |
| Task type = performance optimization | Ralph Loop (auto) | Needs measurable iterations: benchmark → improve → benchmark |
| Task type = complex refactoring (>3 files, same concern) | Ralph Loop (auto) | One pass rarely catches all ripple effects |
| Task type = test coverage improvement | Ralph Loop (auto) | Incrementally discovers edge cases |
| Task type = UI polish / visual iteration | Ralph Loop (auto) | Screenshot → adjust → screenshot → adjust |
| All other tasks (new features, bug fixes, CRUD, schema) | Standard TDD | Single-pass is sufficient |

**[If Ralph Loop mode]:**

1. Compose the iteration prompt using the template from `~/.claude/WORKFLOW-REFERENCE.md` § "Ralph Loop Prompt Template":
   - Include: task description + acceptance criteria (from Task Master `get_task`)
   - Include: applicable type-specific steps (UI design system, DB migration, API patterns)
   - Include: TDD constraints (all tests must pass)
   - Include: completion signal instruction (`<promise>TASK COMPLETE</promise>`)
2. Invoke: `/ralph-loop:ralph-loop "<composed prompt>" --max-iterations 15 --completion-promise "TASK COMPLETE"`
3. Ralph Loop runs fully autonomously — each iteration sees previous work in files/git and incrementally improves
4. Loop ends when `<promise>TASK COMPLETE</promise>` is output OR max iterations reached
5. After loop ends → **skip directly to STEP 3 (Verification)** — no manual pause, no user intervention
6. If max iterations reached without promise → proceed to STEP 3 anyway (Stall Guard: verification catches gaps; if critical → Self-Healing creates follow-up task and auto-continues)
7. **Re-entry rule**: If Self-Healing sends this task back to STEP 2 (IMPLEMENT), use **Standard TDD mode** for the fix — do NOT re-run the full Ralph Loop (prevents infinite Ralph → fail → Ralph loop)

**[If Standard TDD mode]:**

- Invoke skill: `/superpowers:test-driven-development`
- Follow the strict Red-Green-Refactor cycle:

1. **Red**: Write a failing test first for the task requirements
2. **Green**: Write the minimum code to make the test pass
3. **Refactor**: Clean up while keeping tests green

**Backend Implementation** (if task involves API routes, server logic, database):
- **Node.js/Express/Fastify**: Invoke `/nodejs-backend-patterns` (preferred for Node.js stack)
- **Other backends**: Invoke `/everything-claude-code:backend-patterns`
- Covers: middleware patterns, error handling, authentication flows, database query optimization, caching strategies

**UI Implementation** (if task involves frontend/UI components):
- Invoke `/everything-claude-code:frontend-patterns` for React, Next.js, state management, and performance best practices
- Check `docs/PROJECT-STATUS.md` → Phase 3 → "Design System Initialized"
- If "no" → invoke `/design-engineer:init` to establish a design system (tokens, spacing, typography), then set field to "yes"
- If "yes" → skip (design system already established for this project)
- Then invoke `/document-skills:frontend-design` for each UI component — creates production-grade, visually polished interfaces
- Use `/design-engineer:audit` periodically to check code against the design system for consistency
- This ensures all UI components share a cohesive look rather than being built ad-hoc

**Database Migration** (if task involves DB schema changes):
- **If task involves CRUD operations for a Supabase table** → invoke skill: `/implement-crud`
  - This skill automatically handles: table creation, CRUD functions, validation, error handling, AND RLS policies
  - Preferred over manually writing migration SQL + RLS
- **If manual migration needed** (schema changes beyond CRUD):
  - Use Supabase MCP `apply_migration` to create and apply migrations
  - Or CLI fallback: `supabase migration new <description>` + write SQL
- **⚠️ RLS Policy Check** (Supabase — CRITICAL):
  - Every new table MUST have Row Level Security (RLS) policies defined
  - Supabase enables RLS by default → without policies, ALL queries return empty arrays (no error!)
  - The `/implement-crud` skill handles this automatically
  - If writing manually, minimum RLS for each table:
    ```sql
    ALTER TABLE public.<table_name> ENABLE ROW LEVEL SECURITY;
    CREATE POLICY "Users can read own data" ON public.<table_name>
      FOR SELECT USING (auth.uid() = user_id);
    CREATE POLICY "Users can insert own data" ON public.<table_name>
      FOR INSERT WITH CHECK (auth.uid() = user_id);
    ```
  - If a table should be publicly readable (e.g., blog posts): `USING (true)` for SELECT
  - Verify with Supabase MCP `get_advisors` (type: "security") — this automatically detects missing RLS policies, unencrypted columns, and other security issues. **Mark as "advisors_ran=true" for this task** (so Verification Pipeline Layer 7 can skip redundant re-run if no additional DB changes)
  - Also verify with Supabase MCP `execute_sql`: `SELECT tablename, policyname FROM pg_policies;` — confirm policies exist
  - Test that queries return data AFTER creating RLS policies — empty results usually mean missing policies
- Test migration locally: `supabase db reset` (applies all migrations from scratch)
- **Regenerate TypeScript types** after migration:
  - Use Supabase MCP `generate_typescript_types` to auto-generate types matching current schema
  - Save output to `src/lib/database.types.ts` (or your project's type path)
  - Commit the updated types alongside the migration
- Migration must be committed alongside the code that uses the new schema

**Payment Implementation** (if Has Payment = yes AND task touches checkout, billing, or subscriptions):
- **Product & Price Setup**:
  - Use Stripe MCP `create_product` + `create_price` to set up products/prices programmatically
  - CLI fallback: `stripe products create --name "..."` + `stripe prices create --product prod_xxx --unit-amount 1000 --currency usd`
  - Store Stripe product/price IDs in config or DB (never hardcode in frontend)
- **Checkout / Subscription Integration**:
  - Use Stripe.js + Elements for card input (PCI DSS requirement: card data never touches your server)
  - Create checkout sessions / payment intents server-side only (API route, not client-side)
  - Implement idempotency keys for all payment mutations (prevents duplicate charges)
- **Webhook Handling**:
  - Create webhook endpoint (e.g., `/api/webhooks/stripe`)
  - ALWAYS verify webhook signatures: `stripe.webhooks.constructEvent(body, sig, secret)`
  - Handle minimum events per pattern — see `~/.claude/workflows/stripe.md` § "Webhook Events"
  - Make webhook handlers idempotent (same event delivered twice = same result)
- **Local Testing**:
  - Stripe CLI: `stripe listen --forward-to localhost:3000/api/webhooks/stripe` (run in background terminal / Bash background mode)
  - Trigger test events: `stripe trigger payment_intent.succeeded`, `stripe trigger invoice.payment_failed`
  - Verify via Stripe MCP: `list_charges` / `list_subscriptions` to confirm test transactions
- **Security Verification** (during implementation — also checked in Red Team STEP 4):
  - Chrome DevTools MCP: `list_network_requests` → confirm card data goes to `api.stripe.com`, not your server
  - GitHub MCP `search_code`: search for `sk_test_`, `pk_test_` in non-env files → should find NONE in committed source
  - Verify `STRIPE_SECRET_KEY` and `STRIPE_WEBHOOK_SECRET` are server-only (no `NEXT_PUBLIC_` prefix)
  - Full PCI DSS checklist: `~/.claude/workflows/stripe.md` § "PCI DSS Checklist"
- **MCP Degradation**: If Stripe MCP unavailable → fall back to Stripe CLI for all operations. Full mapping: see § "MCP Fallback Chain" below in this file.
- Use **test mode keys** only during development (`sk_test_` / `pk_test_`). Live keys configured at deploy time (Step 4.3).

**Environment Variable & Secrets Audit** (during implementation):
- Invoke `/everything-claude-code:security-review` skill — it automatically checks for:
  - Secrets exposed to client-side code
  - Missing `NEXT_PUBLIC_` prefix for browser-side variables
  - Hardcoded API keys or credentials in source code
  - Improper environment variable usage patterns
- Key rules to verify:
  - Variables starting with `NEXT_PUBLIC_` are exposed to the browser — only use for truly public values
  - Variables WITHOUT `NEXT_PUBLIC_` are server-only — use for secrets (API keys, service roles)
  - Getting this wrong = silent bug (variable is `undefined` on client) or security leak (secret exposed to browser)

Commit incrementally during implementation when logical chunks are complete:
- Invoke skill: `/commit-commands:commit` (do NOT use manual `git add` + `git commit`)
- Commit message format: `task/<id>: <what was done>`

→ **CHECKPOINT-A**: save state (task_step=2, next_action="VERIFY")

#### STEP 3 — VERIFY (Verification + Alignment Check, scoped by classification)
- Invoke skill: `/superpowers:verification-before-completion`
- **Run verification layers per project CLAUDE.md § "Per-Task Execution Cycle" and `~/.claude/workflows/verification.md`**, scoped by task classification from STEP 1:
  - **[Trivial]**: L1 (static analysis) + L2 (unit tests) only — scoped to changed files via `--findRelatedTests`
  - **[Small]**: L1 + L2 + L4b (acceptance criteria verification)
  - **[Medium/Large]**: Full 8-layer pipeline per Applicability Matrix:
    - L1+L2 parallel → L3 (integration, if API/DB) → L4 (E2E, if UI) → L4b (acceptance criteria) → L5 (visual, if UI) → L6 ALONE (Chrome DevTools trace locks DevTools) → L7+L8 parallel (security + accessibility, if applicable)
    - Parallel optimization details: `~/.claude/workflows/verification.md` § "Parallel optimization"
    - `/design-engineer:audit` in L5 for UI tasks (check against design system)
    - `everything-claude-code:architect` agent for architecture alignment [Medium/Large only]
  - **[Hotfix]**: L1 + L2 + L7 (security) only
  - Fail-fast per layer: if a layer fails, Self-Healing before proceeding
- **Acceptance Criteria Verification** (L4b — all classifications except Trivial):
  - Read criteria from Task Master `get_task`
  - For each criterion: test → PASS/FAIL/PARTIAL with evidence
  - ALL must PASS; FAIL/PARTIAL → Self-Healing → re-test
- **API Contract Check** (if task involves API endpoints):
  - Validate response format matches `docs/architecture.md` API schema
  - Confirm status codes, error formats, and data types are correct
  - Test edge cases: empty inputs, oversized payloads, malformed JSON
- **PRD Alignment Check** [Medium/Large only] (CRITICAL — prevents project drift):
  - Read the corresponding user story / acceptance criteria from `docs/prd.md` for this task
  - Verify the implementation satisfies ALL acceptance criteria listed in the PRD
  - If the implementation deviates from the PRD (e.g., different behavior, missing feature, extra unrequested feature):
    - **Minor deviation** → auto-correct and re-test
    - **Major deviation** → STOP, show the mismatch to the user, ask: "The implementation deviates from the requirements. Should we adjust?"
  - This check prevents "scope creep" (doing more than asked) and "drift" (doing something different)
- **Architecture Alignment Check** [Medium/Large only]:
  - Verify the code follows the patterns defined in `docs/architecture.md` (file structure, naming, API patterns)
  - If a task introduces a new pattern not in the architecture doc → flag for review
- ANY failure → Self-Healing Protocol (per project CLAUDE.md)

#### STEP 4 — RED TEAM / Adversarial Testing (if security-relevant)

> Security-relevant = task involves: user input handling, authentication, authorization, API endpoints, data storage/retrieval, file uploads, payment processing, or external service integration.

- Run Red Team Protocol per `~/.claude/workflows/security.md` § "Red Team Attack Vectors":
  - Use Playwright MCP for dynamic attack simulation against running app
  - Use GitHub MCP `search_code` for static vulnerability pattern search
  - Use Chrome DevTools MCP for runtime monitoring during attacks
- **Category applicability**: Categories 1+3+4 = ALWAYS. Category 2 = if Has Auth = yes. Category 5 = if Has Payment = yes.
- **Findings triage**:
  - Critical/High → fix immediately → re-verify (STEP 3)
  - Medium → fix or create tracked follow-up task
  - Low → create tracked follow-up task

#### STEP 5 — UAT (User Acceptance Test)

- **[Level 1]** Show user what was built (screenshot, demo, walkthrough). Ask: "Does this feature meet your expectations?" Wait for approval.
- **[Level 2]** Skip per-task UAT. Accumulate completed tasks for Sprint Review (see below).
- **[Level 3]** Skip per-task UAT. Log structured summary to `docs/UAT-DEFERRED.md` for each task:
  - If UI task: auto-capture screenshots using Playwright MCP `browser_take_screenshot` for each key screen/state
  ```
  ## Task [ID]: [Title]
  - Acceptance Criteria: [PASS/PARTIAL per criterion]
  - Screenshots: [auto-captured paths — e.g., docs/screenshots/task-5-dashboard.png]
  - Key Screenshot: [path if UI task]
  - Notes: [any caveats or known issues]
  ```
  User reviews this file at Phase 4.6 as a guided review checklist with visual references.

#### STEP 6 — REVIEW (Code Review, Multi-Agent — scoped by classification, BEFORE PR)

> **[Trivial/Hotfix]**: SKIP STEP 6 entirely (single-agent review embedded in STEP 7 PR).

**Preparation:**
- Invoke `/superpowers:requesting-code-review` to prepare review context: key changes, risk areas, review focus points

**Review — agent selection by classification** (per project CLAUDE.md § "Per-Task Execution Cycle" and `~/.claude/WORKFLOW-REFERENCE.md` § "Review Agent Matrix"):
- **[Small]**: 3 agents — Invoke `/pr-review-toolkit:review-pr` with:
  - code-reviewer: bugs, logic errors, quality
  - silent-failure-hunter: error handling, fallback behavior
  - pr-test-analyzer: test coverage gaps
- **[Medium]**: agents selected by task type (see `~/.claude/WORKFLOW-REFERENCE.md` § "Review Agent Matrix"):
  - Pure logic: code-reviewer + pr-test-analyzer (+ type-design-analyzer optional)
  - UI component: code-reviewer + code-simplifier (+ comment-analyzer optional)
  - API/DB: code-reviewer + silent-failure-hunter + security-reviewer
  - Auth/security: code-reviewer + silent-failure-hunter + security-reviewer (+ all others optional)
  - Refactor: code-reviewer + code-simplifier + pr-test-analyzer
  - Config/infra: code-reviewer (+ pr-test-analyzer optional)
- **[Large]**: all 6 agents via `/pr-review-toolkit:review-pr`:
  - code-reviewer, silent-failure-hunter, code-simplifier, comment-analyzer, pr-test-analyzer, type-design-analyzer
  - + `everything-claude-code:security-reviewer` agent if auth/input/API task
- **If auth/input/API task** (any classification): invoke `everything-claude-code:security-reviewer` agent (deep post-implementation analysis — flags SSRF, unsafe crypto, OWASP Top 10; different from design-time skill in STEP 2)
- **[Level 4 — Maintenance]**: max 2 agents only (code-reviewer + 1 most relevant per task type). Skip optional agents.

**Process feedback:**
- Invoke `/superpowers:receiving-code-review` to process review feedback systematically
- If blocking findings → auto-fix → re-verify STEP 3 (max 2 fix rounds)
- After 2 fix rounds with remaining findings:
  - Medium/Low findings → commit with findings documented in PR description + create follow-up tasks → proceed to STEP 7
  - Critical/High findings still open → User Escalation: "Accept the risk and continue? Or need more time to fix?"
    - User accepts risk → record decision in ADR + create tracked GitHub issue + proceed
    - User says fix → reset fix counter to 0 → 2 more rounds (max 1 such reset per task; after that → DEFERRED or DECOMPOSED)
- If architecturally unfixable → create follow-up task + `/architecture-decision-records` + User Escalation
- → **CHECKPOINT-B**: save state (task_step=6, next_action="COMMIT")

#### STEP 7 — COMMIT & MERGE (Superpowers Skills)

This step is FULLY AUTOMATED after code review passes. Use existing skills instead of manual git commands.

**7.1 - Commit + Push + Create PR**
- Invoke skill: `/commit-commands:commit-push-pr`
- This skill automatically handles: staging, commit message, push, and PR creation
- **Wait for CI**: poll GitHub MCP `pull_request_read` every 30s until checks complete (max 10 min timeout)
  - Checks pass + no conflicts → proceed to merge
  - Checks fail → Self-Healing Level 1 (fix CI issues) → re-push → re-poll
  - Timeout → log warning + proceed (checks may be slow, not necessarily failing)
- When the skill asks for PR details, provide the following context:
  ```
  PR Title: feat(task-<id>): <short task title>

  PR Body should include:
  ## Summary
  <2-3 sentences explaining what this task implements and why>

  ## Changes
  - <file1>: <what changed>
  - <file2>: <what changed>

  ## Task Details
  - **Task ID**: <id>
  - **Task Title**: <title>
  - **Dependencies**: <list of tasks this depended on>
  - **Sprint**: <sprint name>

  ## Testing
  - [x] Unit tests written and passing
  - [x] All existing tests still passing
  - [x] Code review by AI subagent completed

  ## Architecture Alignment
  Follows the architecture defined in `docs/architecture.md`:
  - <how this task aligns with the technical design>
  ```

**7.2 - Merge & Finish Branch**
- Invoke skill: `/superpowers:finishing-a-development-branch`
- This skill guides the merge decision (squash merge to main) and handles:
  - PR merge strategy selection
  - Remote branch cleanup after merge
  - Switching back to main and pulling latest
- **Post-merge regression check**: run full test suite on main after merge
  - If regression → auto-revert → Self-Healing L2 → fix → return to STEP 3 (verify)
  - Merge-regression loop limit: max 2 revert-fix-remerge cycles per task. On 3rd failure → DECOMPOSE task or DEFER with ADR

**7.3 - Cleanup Stale Branches**
- Invoke skill: `/commit-commands:clean_gone`
- This skill removes all local branches marked as `[gone]` (already deleted on remote)
- Ensures no stale branches remain locally

**7.4 - Verify Clean State**
After skills complete, display:
```
Git Status:
  Branch: main (up to date)
  Local branches: main only ✅
  Stale remotes: none ✅
```

#### STEP 8 — CLOSE (Mark Complete & Update Status)
- Set task status to `done` in Task Master
- Update `docs/TRACEABILITY.md`: mark task's REQ status (COMPLETE/PARTIAL) with evidence
- GitHub MCP `issue_write`: create issue for any deferred Medium/Low findings from Red Team or Review
- Check if new tasks are unblocked by this completion
- [Medium/Large tasks with novel patterns]: invoke `/everything-claude-code:continuous-learning` to extract reusable patterns for future tasks
- Update `docs/PROJECT-STATUS.md`
- Display updated progress tree
- → **CHECKPOINT-C**: save state (task_step=8, next_action="NEXT_TASK")
- [Large tasks]: invoke `/everything-claude-code:strategic-compact` to free context before next task

#### STEP 9 — NEXT (Continue or Pause — Trivial/Hotfix auto-continue; Small/Medium/Large check Sprint boundary)
- **[Level 1]** Ask user: "Continue to next task?" Wait for response:
  - "continue" / "next" → proceed (go to STEP 1 for next task)
  - "pause" / "stop" → save state and stop
  - Describe a change → update tasks via Task Master, then continue
- **[Level 2]** Check Task Master for next task's Sprint membership:
  - If next task belongs to the **same Sprint** (compare Sprint label in task metadata) → auto-continue to STEP 1
  - If next task belongs to a **different Sprint** OR no tasks remain → run Sprint Review first, then pause for user approval before starting next Sprint
  - Sprint membership is determined by Step 2.4 grouping and tracked in `docs/PROJECT-STATUS.md` → "Tasks in Current Sprint"
- **[Level 3/4]** Auto-continue always. Sprint Review automated steps still run at boundaries but do NOT pause.
  - **Level 4** (Maintenance — Phase 5 only): same as Level 3 but with simplified Sprint Review (Mini only) and max 2 review agents.
  - **Level 3/4 documented safety pauses** (even Level 3/4 stops for these):
    - Unfixable Critical/High security findings (Red Team or security-reviewer agent)
    - >50% of Sprint tasks are blocked (Stall Guard Sprint-Level Escape Valve)
    - DB migration failure with data corruption risk (Step 4.3.0b)
    - Phase 1.5 Quality Gate (always mandatory) and Phase 4.6 Final UAT (always mandatory)

---

### Stall Guard (Anti-Block Rule)

No single task may block the entire workflow indefinitely. Safety nets in escalation order:

1. **Ralph Loop cap**: `--max-iterations 15` prevents infinite polishing. After max → proceed to STEP 3 (Verify). Manual override: `/ralph-loop:cancel-ralph` to immediately stop any stuck loop.
2. **Self-Healing chain**: L1 auto-fix → L2 deep investigation → L3 rollback → L4 user escalation.
3. **Task-Level Escape Valve**: If a task hits L4 escalation AND user is unavailable (Level 3 automation):
   - Mark task as `blocked` in Task Master with diagnostic reason
   - Create GitHub issue with full context (error logs, Self-Healing attempts, root cause hypothesis)
   - **Auto-continue to `next_task`** — skip the blocked task, other tasks may be unblocked
   - Blocked task revisited when dependencies resolve or user returns
4. **Sprint-Level Escape Valve**: If >50% of Sprint tasks are blocked → auto-trigger Sprint Review → present all blockers → **pause for user** (even Level 3 stops here — something is fundamentally wrong)

> **Design principle**: The workflow always moves forward. Blocked tasks are parked, not barriers.

---

### Sprint Review (ALL Levels — at Sprint Boundaries)

> **Canonical source**: `~/.claude/workflows/sprint-review.md` (step definitions + Size x Level scaling matrix). The following are implementation details; in case of conflict, sprint-review.md takes precedence.

When a Sprint's last task is completed, run these automated checks **regardless of automation level**.

Full details: `~/.claude/workflows/sprint-review.md`

**Automated steps (all levels):**

1. Display Sprint summary:
   ```
   Sprint [N] Complete: [Sprint Name]
   ═══════════════════════════════════
   ✅ Task 1: [name] — merged
   ✅ Task 2: [name] — merged
   ✅ Task 3: [name] — merged
   ✅ Task 4: [name] — merged
   ═══════════════════════════════════
   ```
2. **Sprint Alignment Audit** (auto, prevents drift):
   - `everything-claude-code:architect` agent: analyze architecture compliance (implementation vs `docs/architecture.md`)
   - **PRD Traceability Check** (bidirectional):
     - Read `docs/TRACEABILITY.md` → for each sprint task, verify REQ mapping exists
     - For each REQ expected this sprint: verify status = COMPLETE
     - Classify: ✅ COMPLETE | 🔶 PARTIAL | ❌ UNMAPPED | 🔀 DEVIATED
     - BLOCK sprint closure if any ❌ UNMAPPED exists
   - **UI Consistency** (if Has UI = yes): Invoke `/design-engineer:audit` to check all UI components against the design system
   - If ⚠️/🔀 drift detected → auto-create corrective tasks in Task Master (GitHub MCP `issue_write` for tracking)
   - If 🔀 DEVIATED → present to user: "The PRD requires X, but the actual implementation is Y. Accept the deviation or correct it?" → update PRD or create fix task
   - Display alignment report:
     ```
     Sprint [N] Alignment Report:
       PRD Coverage:    [X/Y] requirements addressed ✅/⚠️
       Architecture:    patterns followed ✅/⚠️ [list deviations if any]
       UI Consistency:  design system audit ✅/⚠️ [list violations if any]
     ```
   - Max 2 correction rounds per Sprint (loop-breaker)
3. **Code Health**:
   - `everything-claude-code:refactor-cleaner` agent: IDENTIFY dead code, unused imports, duplicate logic → output report only
     - Simple fixes (unused imports, dead vars): auto-fix + commit directly
     - Complex refactors: create corrective tasks in Task Master for next Sprint
   - Invoke `/everything-claude-code:continuous-learning` to extract reusable patterns
   - Invoke `/superpowers:writing-skills`: if repeating patterns detected → create project-specific custom skill via `/document-skills:skill-creator`
   - Supabase MCP `get_advisors` (security + performance): DB health check **(if DB Backend = supabase)**
   - Chrome DevTools performance trace: compare with sprint baseline **(if Has UI = yes)**
   - **Module Health Scan** (if project has ≥3 modules under `src/`):
     - Per-module metrics: file count, lines, complexity, coverage, self-healing incidents
     - Score each module A-F. Score C or below → auto-create refactoring task in Task Master
     - **Drift cap**: refactoring tasks ≤20% of next Sprint points; feature/PRD tasks always take priority
     - Refactoring tasks carry **behavior preservation constraint** (zero test regression, no out-of-scope changes)
     - Update `docs/PROJECT-STATUS.md` → Module Health table
     - Details + drift prevention rules: `~/.claude/workflows/module-health.md`
4. **Design System** (if Has UI = yes):
   - Invoke `/design-engineer:extract` to extract design patterns from completed code into `system.md`
   - Invoke `/design-engineer:status` to display current design system state
5. **Documentation**:
   - `everything-claude-code:doc-updater` agent: auto-generate/update README, API docs, changelogs
   - Invoke `/claude-md-management:revise-claude-md` to auto-update project CLAUDE.md with Sprint learnings (only modify `## Project-Specific Additions` section, not template content)
   - [ONLY at Phase transitions 0→1, 1→2, 2→3, 3→4]:
     - `/claude-md-management:claude-md-improver`: deep audit project CLAUDE.md structure + accuracy (preserve template markers)
     - `/document-skills:doc-coauthoring`: co-author transition documentation with user
   - Update `docs/PROJECT-STATUS.md` with sprint summary + velocity metrics
6. **Velocity Report** (always display):
   ```
   Sprint [N] Summary:
   ├── Tasks completed: X/Y (complexity-weighted: Σ points completed / Σ points planned)
   ├── Velocity trend: [current sprint points] vs [3-sprint rolling average]
   ├── Self-healing activations: A×L1, B×L2, C×L3, D×L4
   ├── Red team findings: X total (Y fixed, Z deferred)
   ├── Test coverage: XX% (±X% from last sprint)
   ├── Build success rate: XX%
   ├── Performance: [baseline comparison result]
   ├── DB health: [Supabase advisor summary]
   ├── Stripe health: webhook endpoint reachable + test event delivery verified **(if Has Payment = yes)**
   └── Secret age check: flag secrets older than rotation schedule
   Sprint [N] Gate: PASS/FAIL + timestamp + any deferred items
   ```

**User review steps (Level 2 only — Level 1 already reviews per-task, Level 3 defers to Phase 4.6):**

7. Invoke `/document-skills:webapp-testing` to demo all completed features to the user
8. Ask user: "Do all the features in Sprint [N] meet your expectations? What adjustments are needed?"
9. If user requests changes → create new tasks in Task Master, re-enter execution loop
10. If user approves → proceed to next Sprint

**Context management (ALWAYS — runs LAST after all other steps):**

11. Write final CHECKPOINT before compaction (include sprint gate result)
12. Invoke `/everything-claude-code:strategic-compact` to free context before starting next Sprint

**Loop-breaker rule**: Corrective tasks created by Sprint Review (both from Alignment Audit and user feedback) are executed within the current Sprint context. They do NOT trigger another Sprint Review upon completion. Sprint Review only runs once per planned Sprint boundary. Maximum 2 correction rounds per Sprint; if user requests a 3rd round, ask: "We suggest deferring the remaining adjustments to the next Sprint. Is that okay?"

**Final Sprint edge case**: If the last Sprint's alignment audit creates corrective tasks:
- Execute them immediately (within 1 correction round, no deferral option since there's no next Sprint)
- If corrective tasks are too complex to fix quickly → ask user: "The last Sprint has unresolved issues. Should we handle them as v1.1 (Phase 5), or fix them now?"
- If user chooses to defer → record as Phase 5 backlog in PROJECT-STATUS.md Notes and proceed to Phase 4

---

### Parallel Execution (When Applicable)

When Task Master identifies independent tasks with no shared dependencies:

1. **Identify**: Task Master finds parallelizable tasks (e.g., Task 5, 6, 7 are independent)
1b. **Validate Independence** (CRITICAL — prevent merge conflicts):
   - Use `/superpowers:dispatching-parallel-agents` to analyze task boundaries
   - Same file modified by 2+ tasks → FORCE sequential
   - Same DB table schema modified → FORCE sequential
   - Same API endpoint modified → FORCE sequential
   - No conflicts detected → APPROVE parallel execution
2. **Create branches + worktrees**: Invoke `/superpowers:using-git-worktrees` to create isolated worktrees for each task
   - This skill creates branches AND worktrees in one step
3. **Dispatch**: Invoke `/superpowers:subagent-driven-development` to execute independent tasks in parallel within the current session
   - Alternative: `/superpowers:dispatching-parallel-agents` for multi-session parallel execution
4. **Each agent follows**: TDD → Verify → Review cycle independently
5. **Each agent commits**: Final commit on its own branch
6. **Sequential PR & Merge**: For each completed parallel task:
   - Invoke `/commit-commands:commit-push-pr` to commit + push + create PR
   - Invoke `/superpowers:finishing-a-development-branch` to merge
   - Pull main before next merge to avoid conflicts
7. **Cleanup**: Invoke `/commit-commands:clean_gone` to remove all stale local branches + worktrees
8. **Update**: Task Master marks all completed tasks as done

**Partial Parallel Failure Recovery**:
If one parallel task fails while others succeed:
1. **Identify**: Which task failed and at what stage (test, review, merge)?
2. **Pause merges**: Do NOT merge remaining succeeded tasks yet — prevent cascading conflicts
3. **Fix the blocker**: Invoke appropriate Self-Healing Protocol for the failed task
4. **Resume merges**: After fix, merge ALL parallel tasks sequentially in order (lowest task ID first), pulling main between each merge
5. If the failed task cannot be auto-fixed → escalate to user, merge succeeded tasks first, then create a follow-up task for the failed one

---

### Phase 3 → Phase 4 Transition

When the final Sprint Review completes and all tasks are done:

1. Verify: Task Master reports 100% tasks complete (no remaining tasks)
2. Display:
   ```
   Phase 3: Implementation — COMPLETE
   ═══════════════════════════════════
   All [N] tasks completed and merged to main.
   Proceeding to Phase 4: Deployment & Launch
   ```
3. Update `docs/PROJECT-STATUS.md`: Phase = 4, Step = 4.1
4. Proceed to Phase 4.1: Pre-Launch Testing Gate

---

### Bug Encountered During Implementation

If a bug is found during any task:

1. **STOP** current implementation
2. Invoke skill: `/superpowers:systematic-debugging` — 4-phase process:
   - Root cause investigation (gather evidence, no guessing)
   - Pattern analysis (is this a systemic issue?)
   - Hypothesis testing (verify theory before fixing)
   - Implementation (fix with test to prevent regression)
3. Invoke skill: `/superpowers:verification-before-completion` to confirm fix is solid
4. **Resume** task execution after fix is verified

### Mid-Project Requirement Changes

If the user requests changes during implementation:

1. **Task Master**: Add new tasks or update existing ones
2. **Task Master**: Update affected downstream tasks to reflect the change (use `get_tasks` → identify impacted tasks → update each)
3. **Task Master**: Re-validate dependencies (use `get_tasks` to check for circular deps)
4. **Update `docs/TRACEABILITY.md`**: map new/changed tasks to PRD requirements (or create new REQ entries if requirements changed)
5. **Show updated progress tree**
6. **Resume** execution loop

### Self-Healing Protocol (Automatic Error Recovery)

> **Core principle**: Every error triggers an automatic fix attempt. Only escalate to user after 2 failed auto-fix attempts per level.
> **Full details**: `~/.claude/workflows/self-healing.md`

#### Escalation Chain (applies to ALL errors)

Each level has an independent budget. No cumulative limit — levels are self-contained. Meta-limit: max 3 L4 escalations per task → task must be DEFERRED or DECOMPOSED.

```
Error Detected
  ↓
Level 1: Specialized Auto-Fix (max 3 attempts)
  - Build/Type error  → `everything-claude-code:build-error-resolver` subagent (via Task tool) → re-build
  - Test failure       → `/superpowers:systematic-debugging` → re-test
  - Lint error         → `npm run lint -- --fix` → re-lint
  - Merge conflict     → `/superpowers:finishing-a-development-branch` → auto-resolve
  - Deployment failure  → `/vercel:logs` → diagnose → auto-fix config or code
  - MCP tool failure   → CLI fallback (see MCP Fallback Chain below)
  ↓ (if Level 1 exhausts 3 attempts)
Level 2: Deep Investigation (max 2 attempts)
  - `/superpowers:systematic-debugging` with full 4-phase process
  - Root cause analysis → pattern detection → hypothesis testing → fix
  - `/superpowers:verification-before-completion` to confirm
  ↓ (if Level 2 exhausts 2 attempts)
Level 3: Rollback & Pivot (max 1 attempt)
  - Save partial work: git stash push -m "L3-partial-[task-id]-[timestamp]"
  - Rollback: git checkout [last checkpoint SHA]
  - `/architecture-decision-records`: document WHY original approach failed
  - Design MINIMAL alternative approach
  - If minimal change works → apply + re-run FULL verification pipeline
  - If minimal change insufficient → full re-implement from STEP 2
  ↓ (if Level 3 fails)
Level 4: User Escalation (terminal)
  - Display: what failed, what was tried (all 3 levels), diagnosis so far
  - Ask user: "Automatic repair was unsuccessful and your help is needed. Here is the diagnostic information: ..."
  - Present options: fix together, skip task, modify requirements
  - If user provides direction → reset L1-L3 budgets → restart from Level 1
  - **Meta-limit**: Max 3 L4 escalations per task → then must DEFER or DECOMPOSE task
```

#### MCP Fallback Chain

When an MCP tool fails (timeout, connection error, API error):

```
MCP Tool Fails
  ↓
Retry 3× with backoff (5s→15s→45s)
  ↓ (still fails after 3 retries)
Fall back to CLI equivalent:
  - Supabase MCP `apply_migration`     → `supabase db push`
  - Supabase MCP `execute_sql`         → `supabase db reset` + local psql
  - Supabase MCP `generate_typescript_types` → `supabase gen types typescript --local`
  - Supabase MCP `get_project_url`     → read from `.env.local` or `supabase status`
  - Supabase MCP `get_advisors`        → manual SQL security checks
  - Chrome DevTools MCP                → `npx lighthouse <URL>`
  - GitHub MCP `create_repository`     → `gh repo create`
  - Stripe MCP `create_product`        → `stripe products create --name "..."`
  - Stripe MCP `create_price`          → `stripe prices create --product prod_xxx --unit-amount 1000 --currency usd`
  - Stripe MCP `list_products`         → `stripe products list`
  - Stripe MCP `list_charges`          → `stripe charges list`
  - Stripe MCP `retrieve_customer`     → `stripe customers retrieve cus_xxx`
  - Stripe MCP `list_subscriptions`    → `stripe subscriptions list`
  - Context7 MCP `resolve-library-id`  → WebSearch for "[library] documentation [year]"
  - Context7 MCP `query-docs`          → WebFetch official docs URL + extract relevant content
  ↓ (CLI/fallback also fails)
Escalate to user: "Both MCP and CLI tools are unable to connect. Please check your network or tool configuration."
```

### Hotfix Workflow (Post-Launch Production Bugs)

When a critical bug is found in production AFTER Phase 4 launch:

1. **Assess severity**: Is the app broken for users? Data at risk?
2. **Create hotfix branch**: Use `/superpowers:using-git-worktrees` to create `hotfix/<bug-description>` from main
3. **Invoke `/superpowers:systematic-debugging`** — follow the 4-phase process
4. **Invoke `/superpowers:test-driven-development`** — write regression test FIRST, even for hotfixes
5. **Implement the fix** — minimum change to resolve the issue
6. **Invoke `/superpowers:verification-before-completion`** — run full test suite
6b. **If security-relevant hotfix** (auth, input handling, API, data access): run abbreviated Red Team Protocol (relevant attack vectors from Categories 1+2 only) → fix any Critical/High findings before merge
7. **Fast-track merge**: `/commit-commands:commit-push-pr` → `/superpowers:finishing-a-development-branch`
8. **Invoke `/commit-commands:clean_gone`** — cleanup the hotfix branch
9. **Redeploy**: Invoke deployment skill (`/vercel:deploy` or platform equivalent)
10. **Verify production** is fixed (invoke `/vercel:logs` or check manually)
11. **Update Task Master**: Add the hotfix as a completed task for tracking
12. **Post-mortem note** in `docs/PROJECT-STATUS.md` → Hotfix Log table
13. **If hotfix addresses a tracked REQ** → update `docs/TRACEABILITY.md` status

**On ANY error during hotfix** → Self-Healing Protocol with reduced budget: L1 max 2 attempts only; L1 fail → User Escalation immediately (skip L2/L3 for urgency).

---

## Phase 3 Complete → Phase 4

After all Phase 3 steps are complete, read and execute Phase 4:

Read `~/.claude/commands/phase4-launch.md` for Phase 4 instructions.
