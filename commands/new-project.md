# New Project Workflow: BMAD + Task Master + Superpowers

You are executing a structured new project workflow combining three tools:
- **BMAD** = Brain (strategic planning, PRD, architecture)
- **Task Master** = Manager (task decomposition, dependency tracking, progress)
- **Superpowers** = Discipline (TDD, debugging, code review, verification)

Follow each phase strictly in order. Do NOT skip phases. Wait for user confirmation before moving to the next phase (except where Level 2/3 automation auto-proceeds — see step-specific rules below).

---

## State Tracking (CRITICAL - Read First)

### On Every Session Start
1. Check if `docs/PROJECT-STATUS.md` exists in the project directory
2. If YES:
   - Read it immediately
   - **Check Automation Level** (Level 1, 2, or 3) — this determines pause/approval behavior for the entire session
   - Check skill init flags: Standards Baseline Initialized? Review Methodology Initialized? Design System Initialized?
   - Tell the user: current phase, step, automation level, and ask "Continue?"
   - **Note**: For detailed session start protocol, see project CLAUDE.md § "Instant Resume & Recovery Modes" and `~/.claude/WORKFLOW-REFERENCE.md` § "Pre-flight Checklist Details" — 14 checks numbered 0-12 + 3b
3. If NO → This is a new project, start from Phase 0

### After Every Step Completion
Update `docs/PROJECT-STATUS.md` immediately. The file format:

```markdown
# Project Status: [Project Name]

## Current State
- **Phase**: [0|1|2|3|4|5]
- **Step**: [e.g., 1.3, 2.1, 3.5]
- **Status**: [in_progress|waiting_for_approval|paused]
- **Automation Level**: [1: Full Control | 2: Sprint Managed | 3: Fully Managed]
- **Last Updated**: [timestamp]

## Project Flags
- **Has UI**: [yes/no]
- **DB Backend**: [supabase/prisma/drizzle/none]
- **Has Auth**: [yes/no]
- **Has Payment**: [yes/no]

## Phase Completion
- [x] Phase 0: Initialization
- [x] Phase 1: Strategic Foundation (BMAD)
  - [x] 1.1 Product Brief
  - [x] 1.2 PRD
  - [x] 1.3 Architecture
  - [ ] 1.4 UX Design (skipped)
  - [x] 1.5 Quality Gate
- [ ] Phase 2: Task Decomposition (Task Master)
  - [ ] 2.1 Parse PRD
  - [ ] 2.2 Complexity Analysis
  - [ ] 2.3 Dependency Validation
  - [ ] 2.3b Test Database Isolation (if DB Backend != none)
  - [ ] 2.3c PRD Requirement Traceability Matrix
  - [ ] 2.4 Sprint Planning
- [ ] Phase 3: Implementation
  - Current Sprint: [N]
  - Tasks in Current Sprint: [T1, T2, T3, ...]
  - Standards Baseline Initialized: [yes/no]
  - Review Methodology Initialized: [yes/no]
  - Design System Initialized: [yes/no]
  - Hookify Guardrails Initialized: [yes/no]
  - Automation Recs Initialized: [yes/no]
  - Supabase Project Linked: [yes/no/N/A]
  - TypeScript Types Generated: [yes/no/N/A]
  - Stripe Configured: [yes/no/N/A]
  - Current Task(s): [task id and name] (or multiple if parallel)
  - Completed: [X/Total]
- [ ] Phase 4: Deployment & Launch
  - [ ] 4.1 Pre-Launch Testing Gate (11 sub-steps: 4.1.1–4.1.11)
  - [ ] 4.2 Git Final Cleanup
  - [ ] 4.3 Deploy
    - [ ] 4.3.0a Platform Binding (first deploy only)
    - [ ] 4.3.0b Database Migration to Production
    - [ ] 4.3.1 Preview Deployment
    - [ ] 4.3.2 Preview Verification
    - [ ] 4.3.3 Production Deployment
  - [ ] 4.4 Post-Deployment Smoke Test
  - [ ] 4.5 Monitoring & Alerting Setup
  - [ ] 4.5b CI/CD Pipeline Review & Enhancement
  - [ ] 4.5c Backup & Recovery Strategy
  - [ ] 4.6 Final UAT (User Acceptance)
  - [ ] 4.7 Launch Checklist
  - [ ] 4.8 Final Report

## Deliverables
- [ ] docs/product-brief.md
- [ ] docs/prd.md
- [ ] docs/architecture.md
- [ ] docs/ux-design.md
- [ ] docs/adr/ (Architecture Decision Records)
- [ ] tasks/tasks.json
- [ ] .github/workflows/ci.yml (CI/CD pipeline)
- [ ] system.md (design system, if Has UI)

## Deployment Info
- **Platform**: [e.g., Vercel, Cloudflare, AWS]
- **Production URL**: [e.g., https://myapp.vercel.app]
- **Database**: [e.g., Supabase project URL]
- **Database Direct URL**: [for migrations only — postgresql://...db.supabase.co:5432/postgres]
- **Database Pooler URL**: [for app in production — postgresql://...pooler.supabase.co:6543/postgres]
- **Last Deployed**: [timestamp]
- **Deploy Command**: [e.g., `/vercel:deploy` or `fly deploy`]
- **CI/CD**: [e.g., GitHub Actions — .github/workflows/ci.yml]
- **Monitoring**: [e.g., Sentry DSN, UptimeRobot URL]
- **Backup Strategy**: [e.g., Supabase daily auto-backup / manual weekly]
- **Next Secrets Review**: [date + 6 months from launch]

## Version History
| Version | Date       | Summary                          |
|---------|------------|----------------------------------|
| v1.0    | [date]     | Initial launch                   |

## Module Health (updated at Sprint Review)
| Module | Files | Lines | Complexity | Coverage | SH Incidents | Score | Trend |
|--------|-------|-------|------------|----------|--------------|-------|-------|
| — | — | — | — | — | — | — | — |

Last scan: —
Auto-created tasks: —

## Hotfix Log
| Date | Issue | Fix | Branch |
|------|-------|-----|--------|
| - | - | - | - |

## Notes
[Any important context for resuming work]
```

### Phase Transition Rules
A phase is COMPLETE only when ALL of these are true:

**Phase 0 → Phase 1**: See "Phase 0→1 Transition Gate" below for full criteria (hard + conditional hard + recommended + deferred)
**Phase 1 → Phase 2**: product-brief.md + prd.md + architecture.md all exist AND user approved quality gate AND ADR for key architectural decisions recorded (`docs/adr/` exists with ≥1 ADR)
**Phase 2 → Phase 3**: tasks.json has tasks AND dependencies validated AND `docs/TRACEABILITY.md` created (every PRD requirement mapped to ≥1 task; 0 UNMAPPED) AND user approved sprint plan
**Phase 3 → Phase 4**: ALL tasks marked done (or DEFERRED with user approval) in Task Master + ALL sprint gates passed + no open Critical/High issues + TRACEABILITY.md: every REQ is COMPLETE or DEFERRED (user-approved + GitHub issue tracked)
**Phase 4 → Done**: pre-launch gate passed (11/11), DB migrations applied (4.3.0b), deployed (Preview → Production), smoke tested, monitoring configured, CI/CD active, backup strategy documented, user acceptance approved, launch checklist reviewed
**Done → Phase 5**: user requests new features, bug fixes beyond hotfix scope, or version upgrade

### User Commands for Phase Control
- "Continue" → resume from current step
- "Next" → move to next step/task
- "Skip" → skip current optional step (only 1.4 UX is optional)
- "Pause" → save state and stop
- "Status" → show current PROJECT-STATUS.md + ASCII progress tree
- "Back" → go back to previous step (within same phase only)

### Where to See Progress (Must-Read for Users)
Progress is tracked in **two places**:
1. **`docs/PROJECT-STATUS.md`** — the master status file (phase, step, deliverables checklist)
   - Updated after every step automatically
   - You can open this file in any text editor to see overall progress
   - Or just type "Status" in Claude to see it
2. **ASCII Progress Tree** — displayed in Claude after each task completes:
   ```
   Sprint 1: Foundation
     ✅ 1. Project setup
     ✅ 2. Database schema
     🔄 3. Authentication        ← CURRENT
     ⬜ 4. Base UI components
   Progress: ██████░░░░░░░░░░░░░░ 30% (6/20)
   ```
3. **Task Master** — for detailed task-level info, ask Task Master for status anytime

---

## Tool Ownership Rules (CRITICAL)

Follow project CLAUDE.md § "Conflict Resolution (Core Rules)" and `~/.claude/WORKFLOW-REFERENCE.md` § "Full Conflict Resolution Table" (99 rules) strictly. These are the **single source of truth** — do NOT duplicate routing rules here.

---

## Phase 0: Project Initialization

> **Note**: This workflow is optimized for web projects (Next.js, Node.js API, etc.). React Native projects can follow the development flow (Phases 1-3) but Phase 4 deployment steps will need project-specific adaptation for App Store / Play Store submission.

### Phase 0A: Core Initialization (Required — 7 steps)

**Step 1.** Ask the user for:
   - Project name
   - A brief description of the idea (1-3 sentences is fine)
   - Target users
   - Any known technical preferences (e.g., Next.js, React Native, etc.)
   - Deployment preferences (if any): e.g., Vercel, Netlify, AWS, Cloudflare Pages, Fly.io, self-hosted, or "not sure"
   - If user says "not sure" or has no preference → mark as TBD, will be decided in Phase 1.3 Architecture
   - **Project characteristics** (record answers as flags in PROJECT-STATUS.md):
     - **Has UI?** (yes/no) — affects UX design (Step 1.4), design-engineer usage, Sprint Review UI audit
     - **DB Backend?** (supabase/prisma/drizzle/none) — affects Supabase setup, test isolation (Step 2.3b), CRUD/migration steps, Phase 4.3.0b
     - **Has Auth?** (yes/no) — affects OAuth setup (Step 1.3 Auth section), security review scope
     - **Has Payment?** (yes/no) — affects PCI DSS checks, Red Team Category 5, payment security verification
   - **Automation level** (show user the 3 options):
     - **Level 1 — Full Control**: Every step asks for confirmation. Best for first project or learning.
     - **Level 2 — Sprint Managed** (recommended): Only pause at Sprint boundaries for batch review + final UAT before launch. Most tasks auto-proceed.
     - **Level 3 — Fully Managed**: Only pause at Phase 1 (planning approval) and Phase 4.6 (launch UAT). Everything else auto-proceeds.
     > **Level 4 — Maintenance Mode**: Exclusive to Phase 5, not selectable here. Automatically suggested when the last 3 Sprints have had no L2+ Self-Healing incidents, or manually set by user in Phase 5.
   - **Automation Level Quick Reference**:

     | Pause Point | Level 1 | Level 2 | Level 3 |
     |---|---|---|---|
     | Phase 1 deliverables (1.1-1.4) | Each step | Each step | Auto (reviews at 1.5) |
     | Phase 1.5 Quality Gate | Pause | Pause | Pause |
     | Phase 2 steps | Each step | Auto | Auto |
     | Per-task UAT (Step 3.3c) | Pause | Auto (batch at Sprint Review) | Auto (log to UAT-DEFERRED.md) |
     | Per-task Continue (Step 3.7) | Pause | Auto within Sprint | Auto always |
     | Sprint Review user demo | N/A (per-task) | Pause | Auto |
     | Phase 4 steps (4.2-4.5c) | Each step | Auto | Auto |
     | Phase 4.6 Final UAT | Pause | Pause | Pause |

   - Record the chosen level in `docs/PROJECT-STATUS.md`

**Step 2.** Create project + git init + scaffold (merge of original steps 2/3/4):
   - Create a project directory if it doesn't exist
   - Initialize git: `git init`
   - Initialize the project based on tech stack:
     - **Next.js**: `npx create-next-app@latest . --typescript --tailwind --eslint --app --src-dir`
     - **React Native**: `npx react-native init <project-name>`
     - **Node.js API**: `npm init -y` + install core dependencies
     - **Other**: Use the appropriate project scaffolding tool

**Step 3.** Install test framework + verify `npm test` (CRITICAL — TDD requires this before Phase 3):
   - **Next.js / React**: `npm install -D vitest @testing-library/react @testing-library/jest-dom @vitejs/plugin-react jsdom`
     - Create `vitest.config.ts` with React + jsdom environment
     - Add to `package.json`: `"test": "vitest run", "test:watch": "vitest"`
   - **Node.js API**: `npm install -D vitest`
     - Add to `package.json`: `"test": "vitest run", "test:watch": "vitest"`
   - **React Native**: `npm install -D jest @testing-library/react-native` (Jest comes preconfigured)
   - **Other**: Install the standard test runner for the chosen stack
   - Create a minimal test to verify setup:
     ```typescript
     // src/__tests__/setup.test.ts
     import { describe, it, expect } from 'vitest'
     describe('Test setup', () => {
       it('works', () => { expect(true).toBe(true) })
     })
     ```
   - Run `npm test` to confirm — this MUST pass before proceeding

**Step 4.** .gitignore + GitHub repo (merge of original steps 6/7):
   - Create/update `.gitignore` — MUST include ALL of the following (platform-specific):
     ```gitignore
     # Dependencies
     node_modules/
     # Environment (CRITICAL — never commit secrets)
     .env
     .env.local
     .env.*.local
     # Build output
     .next/
     dist/
     out/
     build/
     # Supabase local
     supabase/.temp/
     # Platform
     .vercel/
     .netlify/
     # Claude Code project settings (may contain API keys)
     .claude/
     # OS
     .DS_Store
     Thumbs.db
     # IDE
     .vscode/settings.json
     .idea/
     # Debug
     npm-debug.log*
     yarn-debug.log*
     # TypeScript
     *.tsbuildinfo
     ```
   - Verify `.gitignore` is committed BEFORE any `.env` file is created (order matters!)
   - Create GitHub remote repository:
     - Use GitHub MCP tool `create_repository` to create the repo (default: private)
     - Ask user if they want public or private
     - Then link local repo: `git remote add origin <repo-url>`

**Step 5.** docs/ + PROJECT-STATUS.md + project CLAUDE.md (merge of original steps 9/11/11b):
   - Create `docs/` directory
   - Create `docs/PROJECT-STATUS.md` with initial state (Phase 0, all unchecked)
   - **Generate project-level CLAUDE.md** (CRITICAL — workflow rules for all sessions):
     - Read template: `~/.claude/templates/workflow-claude.md`
     - Write to `<project-root>/CLAUDE.md`
     - Verify: `head -5 CLAUDE.md` should contain `WORKFLOW-TEMPLATE-START` marker
     - This file is committed to git so team members share the same workflow rules

**Step 6.** Task Master init + BMAD workflow files (merge of original steps 12/12b):
   - Initialize Task Master: `task-master init` (CLI command — creates `tasks/` directory and `tasks.json`)
   - **Initialize BMAD Workflow Files** (CRITICAL — Phase 1 depends on this):
     - **Pre-check**: verify global BMAD commands exist: `ls ~/.claude/commands/bmad-*.md | head -5` — if none found, warn user: "Global BMAD commands are not installed. Please run the BMAD installation process first."
     - Check if `_bmad/` directory exists in project root: `ls _bmad/` — if found, skip
     - If NOT found, initialize BMAD using one of these methods (try in order, 60s timeout for method 1, 30s for method 2):
       1. **npm package** (preferred): `npx bmad-method init` (timeout 60s) — auto-creates `_bmad/` directory with all workflow files
       2. **GitHub template**: `git clone https://github.com/bmad-method/bmad-method.git _bmad_temp && cp -r _bmad_temp/_bmad . && rm -rf _bmad_temp` (timeout 30s)
       3. **Reference project**: if user has an existing BMAD project, ask: "Please provide the path to an existing BMAD project, and I will copy the _bmad/ directory from it."
       4. **Manual**: if all above fail → display diagnostic: which methods were tried, error messages received. Provide manual download URL: "https://github.com/bmad-method/bmad-method — Please download manually and place the _bmad/ directory in the project root."
     - **Verification** (BLOCKER — cannot proceed to Phase 1 without passing):
       - `ls _bmad/bmm/workflows/` should contain subdirectories: `1-analysis/`, `2-plan-workflows/`, `3-solutioning/`
       - Also verify: `ls _bmad/bmm/agents/` exists (agents directory required for Phase 1)
       - If verification fails → display: "BMAD verification failed. Missing directories: [list]. Please check that the _bmad/ structure is complete."

**Step 7.** CI/CD pipeline + initial commit + push (merge of original steps 12c/13):
   - Create `.github/workflows/ci.yml` with minimum pipeline:
     ```yaml
     name: CI
     on: [push, pull_request]
     jobs:
       test:
         runs-on: ubuntu-latest
         steps:
           - uses: actions/checkout@v4
           - uses: actions/setup-node@v4
             with:
               node-version: 20
               cache: 'npm'
           - run: npm ci
           - run: npm test
           - run: npm run build --if-present
     ```
   - Adapt to project's tech stack as needed
   - Initial commit: invoke `/commit-commands:commit` with message "chore: project initialization"
   - Push to remote: `git push -u origin main` (first push only)

### Phase 0B: Platform Integration (auto-execute based on Step 1 project flags)

> **Full-auto principle**: All Phase 0B steps execute automatically based on project flags collected in Step 1.
> No per-step user confirmation needed. Only pause when an **authentication action** is required
> (e.g., `vercel login`, `stripe login`, `supabase login`). After auth completes, auto-continue.

**Deployment Platform Link** (if deployment preference specified, not TBD):
   - Auto-execute `/vercel:setup` (or equivalent for chosen platform): CLI install + login + project link
   - If not logged in → pause: "Please complete the Vercel login in your browser", after login auto-continue
   - If user said "not sure" for platform → mark TBD, auto-execute after Phase 1.3 architecture decision

**Supabase Setup** (only if DB Backend = supabase):
   - Use Supabase MCP `list_organizations` → `create_project` (or `get_project` for existing)
   - Use Supabase MCP `get_project_url` + `get_publishable_keys` → record in PROJECT-STATUS.md
   - Verify Docker running: `docker info` — if not installed: "Please install Docker Desktop first: https://docs.docker.com/get-docker/"
   - `supabase init` → `supabase start` → `supabase link --project-ref <ref>`
   - If not logged in → pause for auth, then auto-continue

**Stripe Setup** (only if Has Payment = yes):
   - Install Stripe CLI: macOS `brew install stripe/stripe-cli/stripe`
   - `stripe login` → if not logged in, pause for browser auth, then auto-continue
   - Verify: `stripe products list`
   - Configure Stripe MCP in project `.claude/settings.json` (test mode key `sk_test_...` only)
   - Scaffold webhook endpoint: `src/app/api/webhooks/stripe/route.ts` with signature verification
   - Test: `stripe listen --forward-to localhost:3000/api/webhooks/stripe` + `stripe trigger payment_intent.succeeded`
   - Record "Stripe Configured: yes" in PROJECT-STATUS.md

**Environment Variable Management** (all projects):
   - Create `.env.example` with ALL required variables and clear comments (Supabase, App Config, Auth Providers, Stripe, External APIs)
   - **Naming convention warning** (Next.js): `NEXT_PUBLIC_` = browser-exposed. Without prefix = server-only.
   - Create `.env.local`: `cp .env.example .env.local` → help user fill real values
   - **Safety check**: `git status` → verify `.env.local` NOT tracked. If tracked → `git rm --cached .env.local`

**Hookify Guardrails** (all projects, recommended):
   - Auto-invoke `/hookify:hookify` to create standard rules:
     - Prevent committing secrets (.env.local, *secret*, *credential*)
     - Prevent direct push to main without PR
     - Enforce tests before commit
     - Warn on implementation without tests (TDD guard)

### Phase 0C: Optional Enhancements (do not block Phase 1)

**Post-init safety check** (recommended):
   - `git status` → verify NO `.env*` files (except `.env.example`) are tracked
   - Read `.gitignore` → verify `.env` and `.env.local` patterns present
   - If any secret file tracked → `git rm --cached` immediately

**MCP Connectivity Verification** (recommended, does not block):
   - GitHub MCP: `get_me` (auth + connection)
   - Context7 MCP: `resolve-library-id` for "react"
   - Playwright MCP: `browser_tabs`
   - Chrome DevTools MCP: `list_pages` (may fail — warning only)
   - Task Master AI: `get_tasks`
   - Supabase MCP: `list_extensions` (if DB Backend = supabase)
   - Stripe MCP: test connection (if Has Payment = yes)
   - Only block if GitHub MCP or Task Master fail (required MCPs)

**Automation Analysis** (recommended, does not block):
   - Invoke `/claude-code-setup:claude-automation-recommender`
   - Apply recommended automations, record in PROJECT-STATUS.md Notes

### Phase 0 Completion

- Update `docs/PROJECT-STATUS.md`: mark Phase 0 complete
- Confirm setup is complete before proceeding

### Phase 0→1 Transition Gate

**Hard requirements** (must pass):
- Repo + git initialized
- `npm test --passWithNoTests` passes
- Task Master `get_tasks` returns valid
- BMAD workflow files (`_bmad/bmm/workflows/` + `_bmad/bmm/agents/` verified)
- Project CLAUDE.md exists with WORKFLOW-TEMPLATE-START marker
- CI pipeline (`.github/workflows/ci.yml`) exists

**Conditional hard requirements** (when applicable):
- Deployment platform linked (if specified, not TBD)
- Supabase verified: `list_extensions` passes (if DB Backend = supabase)
- Stripe verified: CLI + MCP test (if Has Payment = yes)
- Environment variables configured (.env.example + .env.local exist)

**Recommended but non-blocking**:
- Hookify guardrails active
- MCP connectivity verified
- Automation analysis completed

**Deferred items**:
- Deployment platform TBD → auto-execute after Phase 1.3 architecture decision

---

## Phase 1: Strategic Foundation (BMAD Leads)

> Superpowers and Task Master do NOT participate in this phase.

### Step 1.1 - Product Brief
- Invoke BMAD Analyst agent: `/bmad-bmm-create-product-brief`
- The analyst will conduct market research, competitor analysis, and user persona creation
- Output: `docs/product-brief.md`
- **[Level 1+2]** Wait for user review and approval
- **[Level 3]** Auto-proceed to Step 1.2 (user reviews all deliverables at Step 1.5 Quality Gate)

### Step 1.2 - Product Requirements Document (PRD)
- Invoke BMAD Product Manager agent: `/bmad-bmm-create-prd`
- Transform the product brief into a detailed PRD with 20+ sections
- Include user stories, acceptance criteria, and prioritization
- Output: `docs/prd.md`
- **[Level 1+2]** Wait for user review and approval
- **[Level 3]** Auto-proceed to Step 1.3

### Step 1.3 - System Architecture
- Invoke BMAD Architect agent: `/bmad-bmm-create-architecture`
- Design technical architecture based on PRD
- Include tech stack decisions, database schema, API design
- **Deployment platform analysis** (CRITICAL):
  - Analyze the project's requirements (SSR vs static, serverless vs always-on, edge computing needs, budget, scaling needs)
  - Compare 2-3 suitable platforms with pros/cons for THIS specific project
  - Recommend the optimal platform with reasoning
  - Example analysis format:
    ```
    Deployment Platform Analysis:
    ┌─────────────┬──────────┬──────────┬──────────────┐
    │ Platform    │ Fit      │ Cost     │ Reason       │
    ├─────────────┼──────────┼──────────┼──────────────┤
    │ Vercel      │ ★★★★★   │ Free tier│ Best for Next.js │
    │ Cloudflare  │ ★★★★    │ Free tier│ Good edge perf   │
    │ AWS         │ ★★★     │ Pay-use  │ Overly complex   │
    └─────────────┴──────────┴──────────┴──────────────┘
    Recommendation: Vercel (because ...)
    ```
  - If user already specified a platform in Phase 0, validate it's a good fit or suggest alternatives
  - Record the final decision in `docs/architecture.md` under "Deployment Strategy"
- **Auth & OAuth Configuration** (if project uses authentication):
  - Document which auth providers will be used (email/password, Google, GitHub, Apple, etc.)
  - For each OAuth provider, note required callback URLs:
    - Local: `http://localhost:3000/auth/callback` (or `http://localhost:54321/auth/v1/callback` for Supabase local)
    - Production: `https://<your-domain>/auth/callback`
    - Vercel Preview: `https://<project>-*-<team>.vercel.app/auth/callback` (wildcard for preview deployments)
  - Record provider setup instructions in architecture doc (e.g., "Go to Google Cloud Console → OAuth → Add redirect URIs")
  - **Supabase Auth redirect URL configuration** (CRITICAL):
    - Go to Supabase Dashboard → Authentication → URL Configuration
    - Set **Site URL** to production URL (e.g., `https://myapp.vercel.app`)
    - Add ALL redirect URLs to **Redirect URLs** allowlist:
      - `http://localhost:3000/**` (local development)
      - `https://myapp.vercel.app/**` (production)
      - `https://<project>-*-<team>.vercel.app/**` (Vercel preview deployments)
    - Without this, OAuth login will fail with "redirect_uri mismatch" error
  - These MUST be configured in BOTH the OAuth provider's console AND Supabase Dashboard before auth will work
- Output: `docs/architecture.md`
- **Record key architecture decisions** using `/architecture-decision-records` skill:
  - Create `docs/adr/` directory for Architecture Decision Records
  - Document each significant decision (tech stack, database choice, auth strategy, deployment platform, etc.)
  - ADR format: Context → Decision → Consequences → Status
  - These records ensure future sessions understand WHY decisions were made, not just WHAT was decided
- **[Level 1+2]** Wait for user review and approval
- **[Level 3]** Auto-proceed to Step 1.4 (or Step 1.5 if no UI)

### Step 1.4 - UX Design (Optional)
- **If Has UI = no**: Skip this step entirely, proceed to Step 1.5
- If the project needs UI design (Has UI = yes), invoke: `/bmad-bmm-create-ux-design`
- Output: `docs/ux-design.md`
- **[Level 1+2]** Wait for user review and approval
- **[Level 3]** Auto-proceed to Step 1.5

### Step 1.5 - Quality Gate Check **[ALL LEVELS — Cannot be skipped]**
- Invoke BMAD readiness check: `/bmad-bmm-check-implementation-readiness`
- Verify PRD and architecture are aligned and complete
- Fix any gaps before proceeding
- **[Level 3]** Display a consolidated summary of ALL Phase 1 deliverables (product brief + PRD + architecture + UX design + ADRs) for user's first review
- **Wait for user confirmation to proceed** (mandatory at all levels — this is the Phase 1 gate)
- **If user rejects**: Ask which deliverable needs improvement, loop back to the relevant step (1.1/1.2/1.3/1.4) to fix, then re-run Step 1.5

---

## Phase 2: Task Decomposition (Task Master Leads)

> BMAD documents serve as input only. Superpowers does NOT participate.

### Step 2.1 - Parse PRD into Tasks
- **[Level 1]** Wait for user review after task generation
- **[Level 2+3]** Auto-proceed to Step 2.2
- Use Task Master MCP to parse the PRD: `parse_prd` (input: `docs/prd.md`)
- Also provide `docs/architecture.md` as context so tasks include technical implementation details (tech stack, database schema, API endpoints, etc.)
- Automatically generate structured task list with dependencies
- Review generated tasks with the user

### Step 2.2 - Complexity Analysis
- **[Level 1]** Wait for user review after expansion
- **[Level 2+3]** Auto-proceed to Step 2.3
- Run Task Master complexity analysis on all tasks
- Identify tasks that need further breakdown
- Expand complex tasks into subtasks using Task Master `expand_task`

### Step 2.3 - Dependency Validation
- **[Level 1]** Wait for user review of task tree
- **[Level 2+3]** Auto-proceed to Step 2.3b (if DB Backend != none) then Step 2.3c, OR directly to Step 2.3c (if DB Backend = none)
- Validate all task dependencies: use Task Master `get_tasks` to inspect the full dependency graph, check for circular deps
- If circular or invalid dependencies found → manually fix in `tasks/tasks.json` or use Task Master to update task dependencies
- Present final task tree to the user

### Step 2.3b - Test Database Isolation (if using Supabase/database)
- Ensure test environment uses a separate database from development:
  - **Supabase local**: Tests run against the local Supabase instance (`supabase start`), NOT the remote project
  - **Alternative**: Use a separate test schema or `supabase db reset` before test runs to start clean
- Create `.env.test` for test-specific environment variables:
  ```env
  NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
  NEXT_PUBLIC_SUPABASE_ANON_KEY=<local-anon-key-from-supabase-start>
  DATABASE_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres
  ```
  - These point to the local Supabase instance, NOT the remote project
  - Add `.env.test` to `.gitignore` if it contains any real keys; otherwise commit it as a reference
- Add a `test:db:reset` script to `package.json`: `"test:db:reset": "supabase db reset && npm test"`
- Ensure test fixtures/seed data are defined in `supabase/seed.sql` (auto-applied on `db reset`)
- This prevents tests from polluting development data and ensures reproducible test results
- **Auto-proceed to Step 2.3c** after completion

### Step 2.3c - PRD Requirement Traceability Matrix
- Create `docs/TRACEABILITY.md` with bidirectional REQ→Task mapping
- Extract requirements from `docs/prd.md` — each user story, feature heading, or numbered requirement becomes a REQ (format: `REQ-NNN`)
- Map each REQ to one or more Task Master task IDs
- Map each task back to its PRD requirement (orphan check)
- **[Level 1]** Present initial matrix to user for review before Phase 3 starts
- **[Level 2+3]** Auto-validate: if 0 UNMAPPED requirements → PASS and proceed to Step 2.4. Display matrix but don't wait for approval
- **Gate**: 0 UNMAPPED requirements before proceeding (every PRD requirement must have ≥1 task)
- Format follows project CLAUDE.md § "PRD Requirement Traceability"

### Step 2.4 - Sprint Planning
- Group tasks into logical sprints/phases
- Identify tasks that can run in parallel (for Phase 3)
- Present the execution plan:

```
Sprint 1: Foundation      [Tasks 1-4]    (~parallel: 1,2)
Sprint 2: Core Features   [Tasks 5-10]   (~parallel: 5,6)
Sprint 3: Polish & Test   [Tasks 11-15]
Sprint 4: Deploy & Launch [Tasks 16-18]
```

- **[Level 1]** Wait for user approval of the plan
- **[Level 2+3]** Auto-approve if Task Master reports no issues; display plan and continue

---

## Phase 2 Complete → Phase 3

After all Phase 2 steps are complete, read and execute Phase 3:

Read `~/.claude/commands/phase3-execution.md` for Phase 3 instructions.
