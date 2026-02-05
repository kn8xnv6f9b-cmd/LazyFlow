# Phase 4: Deployment & Launch + Phase 5: Evolution

> Continues after Phase 3 is complete (all Sprints finished, Phase 3→4 transition confirmed).
> Status tracking: `docs/PROJECT-STATUS.md`
> Tool ownership: see project CLAUDE.md § "Conflict Resolution"

---

## Phase 4: Deployment & Launch (Superpowers Verifies, Then Deploy)

### Step 4.1 - Pre-Launch Testing Gate (Multi-Layer)

> This is the most comprehensive testing checkpoint. ALL sub-steps must pass before deployment.
> **Execution order**: Gate 4.1.1 (full test suite) must run first as a baseline. Then:
> - **Parallel batch A** (independent, different tools): 4.1.2, 4.1.3, 4.1.4, 4.1.5, 4.1.6, 4.1.8
> - **Sequential batch B** (both use `/document-skills:webapp-testing`, cannot run simultaneously): 4.1.7 → 4.1.9
> Run batch A and batch B concurrently. Within batch B, run 4.1.7 first then 4.1.9.

**4.1.1 - Full Test Suite**
- Ensure we are on `main` branch with all tasks merged
- Invoke skill: `/superpowers:verification-before-completion` — run full test suite on main, confirm all pass with fresh evidence

**4.1.2 - Security Review**
- Invoke skill: `/everything-claude-code:security-review` — final security audit covering OWASP Top 10

**4.1.3 - Red Team Adversarial Testing**
- **Static analysis**: Invoke `/everything-claude-code:security-review` in adversarial mode — review code for exploitable vulnerabilities (OWASP Top 10)
- **Static pattern search**: GitHub MCP `search_code` for dangerous patterns (eval, innerHTML, SQL string concatenation, hardcoded secrets)
- **Dynamic testing**: Invoke `/document-skills:webapp-testing` to interact with the running app as an attacker:
  - **Authentication bypass**: Access protected routes without auth, with expired tokens, with manipulated JWTs
  - **Injection attacks**: SQL injection, XSS (reflected + stored), command injection on all user inputs
  - **Authorization flaws**: Access other users' data, escalate privileges
  - **API abuse**: Rate limiting bypass, mass enumeration, parameter tampering
  - **Data exposure**: Sensitive data in responses, error messages, logs
- **Runtime monitoring**: Chrome DevTools MCP during dynamic tests:
  - `list_console_messages`: check for leaked secrets, stack traces, or internal paths in console
  - `list_network_requests`: verify no sensitive data in API responses, check for unexpected external calls
  - `get_network_request`: inspect specific suspicious requests for payload/header leaks
- Document findings in a Red Team summary (per `~/.claude/workflows/security.md` § "Red Team Attack Vectors")
- Fix ALL critical and high-severity findings before proceeding

**4.1.4 - E2E Tests**
- Invoke skill: `/everything-claude-code:e2e` — run end-to-end tests (Playwright)
- Cover core user journeys: registration → login → main feature → logout

**4.1.5 - Performance Testing**
- Invoke `/document-skills:webapp-testing` to measure page load speed and interaction responsiveness via Playwright
- Use Chrome DevTools MCP for Core Web Vitals measurement:
  - `performance_start_trace` (with reload: true, autoStop: true) — records a performance trace and reports CWV scores
  - `performance_stop_trace` — saves raw trace data for analysis
  - `performance_analyze_insight` — drill into specific insights (e.g., "LCPBreakdown", "DocumentLatency", "RenderBlocking")
- If using Supabase: invoke Supabase MCP `get_advisors` (type: "performance") for database-level performance recommendations
- Key metrics to verify:
  - LCP (Largest Contentful Paint) < 2.5s
  - INP (Interaction to Next Paint) < 200ms
  - CLS (Cumulative Layout Shift) < 0.1
- CLI fallback for standardized scoring: `npx lighthouse <URL> --output=json --only-categories=performance`
- If performance is poor → invoke `/superpowers:systematic-debugging` to investigate and fix before launch

**4.1.6 - Accessibility Testing (a11y)**
- Invoke `/document-skills:webapp-testing` to verify keyboard navigation and screen-reader-friendly structure via Playwright
- Use Chrome DevTools MCP `take_snapshot` to inspect DOM structure for a11y issues (missing ARIA labels, semantic elements)
- CLI fallback for standardized scoring: `npx lighthouse <URL> --output=json --only-categories=accessibility`
- Target: accessibility score ≥ 90
- Check for: missing alt text, color contrast, keyboard navigation, ARIA labels
- Score < 70 is a launch blocker — fix critical a11y issues

**4.1.7 - API Contract Validation** (if project has APIs)
- Invoke `/api-design-principles` skill for validation guidelines and best practices
- Invoke `/document-skills:webapp-testing` to make API calls via Playwright and validate responses programmatically
- Validate ALL API endpoints against `docs/architecture.md` spec
- Check: response schemas, status codes, error formats, pagination, rate limiting headers
- Test edge cases: empty inputs, oversized payloads, malformed JSON, unauthorized access

**4.1.8 - Cross-Browser & Mobile Testing** (if web project)
- Invoke `/everything-claude-code:e2e` skill with multi-browser Playwright config to run core user journeys on:
  - Chromium (desktop + mobile viewport 375px)
  - Firefox (desktop)
  - WebKit/Safari (desktop + mobile viewport 375px)
- Invoke `/document-skills:webapp-testing` for interactive responsive design checks at: 375px (mobile), 768px (tablet), 1280px (desktop)
- Verify core user journeys work across all browsers

**4.1.9 - Chaos & Resilience Testing**
- **Static analysis**: Invoke `pr-review-toolkit:silent-failure-hunter` subagent (via Task tool) to scan codebase for silent failures, inadequate error handling, and swallowed exceptions
- **Runtime testing**: Invoke `/document-skills:webapp-testing` to interact with the app while simulating failure conditions:
  - Database unreachable → graceful error message?
  - External API returns 500 → fallback behavior?
  - Network timeout → loading state + retry?
  - Storage/upload fails → user informed?
- Verify: no data corruption, no exposed stack traces, user-friendly error messages

**4.1.10 - Production Readiness Checklist** (manual verification)
- [ ] Error pages: custom 404, 500, offline page implemented and tested
- [ ] Loading states: skeleton/spinner for every async operation
- [ ] Empty states: meaningful UI when lists/data are empty
- [ ] SEO essentials (if public-facing): meta tags, og:image, sitemap.xml, robots.txt
- [ ] GDPR/Privacy (if applicable): full checklist in `~/.claude/workflows/security.md` § "GDPR Complete Compliance Checklist"
- [ ] PCI DSS (if Has Payment = yes): tokenization (Stripe.js/Elements only — no raw card data on server), amount tamper-proof (server-side pricing), duplicate charge prevention (idempotency keys), webhook signature verification, test keys not in production. Full checklist: `~/.claude/workflows/stripe.md` § "PCI DSS Checklist"
- [ ] Rate limiting: API endpoints have rate limits configured
- [ ] Input validation: all user inputs validated client AND server side
- [ ] No debug artifacts: console.log removed, source maps disabled, debug endpoints removed
- [ ] Load testing: dedicated tool (k6/Artillery) OR sequential Playwright stress test — verify no crashes/memory leaks under expected load
- [ ] Environment parity: Preview deployment behaves identically to Production (same env vars, same DB)
- [ ] Incident Response Plan: `docs/INCIDENT-RESPONSE.md` exists (see `~/.claude/workflows/security.md` § "Incident Response Plan")
- [ ] Secret rotation strategy documented (see `~/.claude/workflows/security.md` § "Secret Rotation Strategy")
- [ ] PRD Traceability: every REQ in `docs/TRACEABILITY.md` is COMPLETE or DEFERRED (0 UNMAPPED/PENDING)
- Any unchecked items → create remediation tasks before proceeding

**4.1.11 - Rollback Readiness** (verify before production deploy)
- [ ] Rollback plan documented
- [ ] Rollback drill completed on Preview (see `~/.claude/WORKFLOW-REFERENCE.md` § "Rollback Drill")
- [ ] DB rollback: corrective migration tested (if DB Backend != none)

**Pre-Launch Gate Summary** — display after all tests:
```
Pre-Launch Test Results:
  ✅/❌ 4.1.1 Full test suite
  ✅/❌ 4.1.2 Security review
  ✅/❌ 4.1.3 Red Team (critical: X, high: X, medium: X)
  ✅/❌ 4.1.4 E2E core journeys
  ✅/❌ 4.1.5 Performance (LCP: Xs, score: X/100)
  ✅/❌ 4.1.6 Accessibility (score: X/100)
  ✅/❌ 4.1.7 API contracts
  ✅/❌ 4.1.8 Cross-browser (Chrome ✅ Firefox ✅ Safari ✅)
  ✅/❌ 4.1.9 Chaos resilience
  ✅/❌ 4.1.10 Production readiness (X/14 items)
  ✅/❌ 4.1.11 Rollback readiness (X/3 items)

  LAUNCH DECISION: [GO / NO-GO]
  Blockers: [list any ❌ items]
```
- ALL items must be ✅ (or N/A if not applicable) for GO decision

**Auto-Retry on Failure** (self-healing gate):
When any gate test (4.1.x) returns ❌:
1. Automatically invoke the appropriate fix workflow from the Self-Healing Protocol:
   - **4.1.1** Test suite failure → `everything-claude-code:build-error-resolver` subagent or `/superpowers:systematic-debugging`
   - **4.1.2** Security finding → auto-fix critical issues → re-run `/everything-claude-code:security-review`
   - **4.1.3** Red team finding → same as 4.1.2 (security fix workflow)
   - **4.1.4** E2E failure → `/superpowers:systematic-debugging` → fix → re-run `/everything-claude-code:e2e`
   - **4.1.5** Performance below threshold → `/superpowers:systematic-debugging` to optimize → re-measure
   - **4.1.6** a11y score too low → auto-fix (add alt text, ARIA labels, semantic elements) → re-test
   - **4.1.7** API contract violation → fix endpoint (schema/status/error format) → re-validate against `docs/architecture.md`
   - **4.1.8** Cross-browser failure → `/superpowers:systematic-debugging` → fix CSS/JS compatibility → re-run multi-browser E2E
   - **4.1.9** Chaos/resilience failure → add missing error handling/fallback → re-run `pr-review-toolkit:silent-failure-hunter` + runtime tests
   - **4.1.10** Production readiness failure → fix specific failed checklist items (e.g., add missing meta tags, configure rate limits, create INCIDENT-RESPONSE.md) → re-check
   - **4.1.11** Rollback readiness failure → document rollback plan / run rollback drill / create corrective migration → re-verify
2. Re-run the failed gate test (max 2 auto-retry attempts per gate)
3. If still ❌ after 2 attempts → mark as blocker, escalate to user: "Gate [X] automatic repair was unsuccessful and your help is needed."
4. Continue testing remaining gates in parallel — **EXCEPT**: if security gates (4.1.2, 4.1.3) or test suite (4.1.1) fail, pause non-critical gates (4.1.5 perf, 4.1.6 a11y) until security/test fixes are applied, as they may run on broken code

- **[Level 1]** User makes final GO/NO-GO call
- **[Level 2+3]** Auto-GO if all items are ✅ or N/A. Auto-NO-GO if any ❌ persists after auto-retry (escalate to user).

**Steps 4.2–4.5c Automation Levels:**
- **[Level 1]** Pause after each step for user confirmation
- **[Level 2+3]** Auto-proceed through all steps until Step 4.6 (UAT)

### Step 4.2 - Git Final Cleanup
- Invoke skill: `/commit-commands:clean_gone` to remove all stale local branches
- Verify clean state:
  ```
  Git Final State:
    Branch: main (up to date with remote) ✅
    Local branches: main only ✅
    Stale remotes: none ✅
    History: clean squash-merge commits ✅
  ```

### Step 4.3 - Deploy (Preview → Production)

Deploy using the platform decided in `docs/architecture.md` → "Deployment Strategy" section.
**Always deploy to Preview/Staging first**, then promote to Production after smoke test passes.

**4.3.0a - Platform Binding** (first deployment only — skip in Phase 5 iterations)

**Vercel Project Binding** (if using Vercel):
- Invoke `/vercel:setup` to install CLI, login, link project, and configure environment variables
  - This skill handles: CLI installation, authentication, project linking, and env var setup
  - This creates `.vercel/` directory (already in `.gitignore`)
- **Environment variables on Vercel** (configure via `/vercel:setup` or Vercel Dashboard):
  - **Preview vs Production**: Set separate values for Preview and Production environments
    - Preview should point to a staging/dev Supabase project (or same project with test data)
    - Production points to the real Supabase project
  - Verify ALL `.env.example` variables are configured on the platform
  - Use Supabase MCP `get_project_url` and `get_publishable_keys` to retrieve correct values
- Configure custom domain (if user has one): Vercel Dashboard → Domains
- **Connection Pooling** (CRITICAL for production, if using Supabase):
  - Supabase provides two database URLs:
    - **Direct URL** (`postgresql://...db.supabase.co:5432/postgres`): For migrations and admin tasks only
    - **Pooler URL** (`postgresql://...pooler.supabase.co:6543/postgres`): For application use in production
  - In production environment variables, use the **Pooler URL** for `DATABASE_URL`
  - Direct connections have a limit (~20 concurrent); pooler handles hundreds
  - If using Prisma/Drizzle, set `DATABASE_URL` to pooler and `DIRECT_URL` to direct connection

**4.3.0b - Database Migration to Production** (every deployment — do NOT skip in Phase 5)

If using Supabase or any database with migrations:
- Use Supabase MCP `apply_migration` to push all pending local migrations to remote Supabase
  - Alternatively, use Supabase MCP `list_migrations` to review pending migrations before applying
  - CLI fallback: `supabase db push` (with `--dry-run` first to preview)
- Verify RLS policies are active on all tables:
  - Use Supabase MCP `execute_sql`: `SELECT schemaname, tablename, policyname, cmd FROM pg_policies WHERE schemaname = 'public';`
  - Verify every `public` table has at least one policy
  - Use Supabase MCP `list_tables` to cross-check — any table without policies is a security risk
- If no new migrations exist since last deployment → this step is a quick no-op check
- **Migration Rollback** (if migration partially fails):
  1. Use Supabase MCP `execute_sql` to check current migration state: `SELECT * FROM supabase_migrations.schema_migrations ORDER BY version DESC LIMIT 5;`
  2. Identify the failed migration and revert manually with a corrective `apply_migration`
  3. Fix the migration SQL, then re-apply
  4. If data corruption risk → escalate to user immediately: "Database migration partially failed. Your confirmation is needed for the rollback plan."

**4.3.1 - Preview Deployment**

**If Vercel**:
- Invoke `/vercel:deploy` without `--prod` flag → creates a Preview URL (e.g., `myapp-abc123.vercel.app`)
- Verify Preview environment variables are correctly set (different from production!)
- Vercel also auto-creates Preview deployments for every PR pushed during Phase 3

**If other platform**:
- Use platform's staging/preview mechanism (invoke Context7 for docs: `/resolve-library-id` + `/query-docs`)
  - Netlify: deploy previews on PRs (automatic)
  - Cloudflare Pages: preview deployments (automatic)
  - AWS/Fly.io: create a staging environment or use a staging branch
- Ensure environment variables are configured on preview environment (separate from production!)

**4.3.2 - Preview Verification**
- Invoke `/document-skills:webapp-testing` to run smoke test against the **Preview URL** (same checklist as Step 4.4)
- If smoke test fails → invoke `/superpowers:systematic-debugging`, fix, and redeploy to preview
- If smoke test passes → proceed to production

**4.3.3 - Production Deployment**

**If Vercel**:
- Invoke `/vercel:deploy` with `--prod` flag → deploys to production
- Invoke `/vercel:logs` to verify deployment is live and healthy

**If other platform**:
- Promote preview to production (platform-specific)
- Verify environment variables match production requirements

**Common for all platforms**:
- Database migrations and RLS verification should already be done in Step 4.3.0b — confirm before proceeding
- Verify deployment is live: load the production URL and confirm it works
- If deployment fails, invoke `/superpowers:systematic-debugging` to diagnose

### Step 4.4 - Post-Deployment Deep Smoke Test

After deployment is live, invoke `/document-skills:webapp-testing` to verify core functionality on production (not just "can the page load"):

1. **Core User Journey**: Use Playwright via `webapp-testing` to walk through the primary user flow end-to-end on production
   - e.g., Sign up → Log in → Use main feature → Log out
2. **Critical Path Verification**: Test 3-5 most important features against requirements in `docs/prd.md`
3. **Edge Case Spot Check**: Test with unusual inputs on production (empty fields, special characters, long text)
4. **Mobile Quick Check**: Use Playwright mobile viewport (375px) to verify responsive layout
5. **Error Path Check**: Trigger a known error (e.g., invalid login) and verify user-friendly error message

```
Post-Deployment Smoke Test:
  ✅/❌ Core user journey works end-to-end
  ✅/❌ Top 3-5 features functional
  ✅/❌ Edge case inputs handled gracefully
  ✅/❌ Mobile viewport renders correctly
  ✅/❌ Error messages are user-friendly
```

- If ANY smoke test fails → rollback deployment immediately, fix via hotfix workflow, redeploy

### Step 4.5 - Monitoring & Alerting Setup

Set up production monitoring BEFORE announcing launch. Use Context7 MCP (`/resolve-library-id` + `/query-docs`) for general docs, or Supabase MCP `search_docs` for Supabase-specific documentation:

- **Error tracking**: Set up Sentry (or equivalent) for runtime error capture
  - Look up setup guide via Context7: resolve `@sentry/nextjs` (or framework equivalent) → query setup docs
  - Configure alert rules: unhandled exceptions, high error rate (> 1% of requests)
- **Supabase production logs** (if using Supabase):
  - Use Supabase MCP `get_logs` to access logs by service: `api`, `postgres`, `auth`, `edge-function`, `storage`, `realtime`
  - Check for recurring errors in `auth` and `postgres` logs after deployment
  - Run Supabase MCP `get_advisors` (type: "security") to verify no security issues in production
  - Run Supabase MCP `get_advisors` (type: "performance") to check for database performance issues
- **Uptime monitoring**: Set up a free uptime monitor
  - Options: UptimeRobot (free tier), Checkly, or Vercel's built-in monitoring
  - Monitor production URL, alert on downtime (email or webhook)
- **Performance monitoring**: Enable Web Vitals tracking
  - If Vercel: invoke `/vercel:setup` to enable Vercel Analytics (built-in)
  - Other: look up `web-vitals` library via Context7 → add reporting endpoint
- **Stripe monitoring** (if Has Payment = yes):
  - Verify webhook endpoint is reachable from Stripe: Stripe CLI `stripe trigger payment_intent.succeeded` → confirm event received
  - Set up Stripe Dashboard webhook alerts: Stripe Dashboard → Webhooks → endpoint → enable email alerts on repeated failures
  - Configure Sentry (or equivalent) to track payment-related errors separately (tag: `payment`)
  - Verify test mode vs live mode: confirm production uses `sk_live_` / `pk_live_` keys (NOT test keys)
  - Check Stripe Dashboard → Events → verify recent events are being delivered successfully
- **Log retention**: Ensure deployment platform retains logs for at least 7 days
  - If Vercel: invoke `/vercel:logs` to verify log access
- Update `docs/PROJECT-STATUS.md` → Deployment Info section with monitoring URLs

### Step 4.5b - CI/CD Pipeline Review & Enhancement (GitHub Actions)

The basic CI pipeline (`.github/workflows/ci.yml`) was created in Phase 0. This step reviews and enhances it for production readiness:

1. Review and enhance `.github/workflows/ci.yml` (created in Phase 0):
   ```yaml
   name: CI
   on:
     push:
       branches: [main]
     pull_request:
       branches: [main]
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
         - run: npx tsc --noEmit
         - run: npm run lint
         - run: npm test
         - run: npm run build
   ```
2. Configure branch protection on GitHub (optional but recommended):
   - Require status checks to pass before merging
   - Require PR reviews (even for solo dev, this prevents accidental pushes to main)
3. **Vercel auto-deploy**: If using Vercel + GitHub integration, pushes to main auto-deploy to production
   - Preview deployments are auto-created for PRs
   - No additional CD config needed
4. Commit if changes made: `/commit-commands:commit` with message "ci: enhance CI pipeline for production readiness"

### Step 4.5c - Backup & Recovery Strategy

Set up database backup for production data:

- **Supabase**:
  - Supabase Pro plan includes daily automatic backups (7-day retention)
  - Free plan: set up manual backups via `supabase db dump > backup_$(date +%Y%m%d).sql`
  - Consider adding a weekly backup cron job or reminder
- **Recovery plan** — document in `docs/PROJECT-STATUS.md`:
  - How to restore from backup: `supabase db reset --linked` (caution: destroys current data)
  - How to rollback a bad migration: `supabase migration repair --status reverted <version>`
  - How to rollback a bad deployment: platform-specific (Vercel: redeploy previous commit)
- **Secrets rotation schedule**:
  - Supabase `anon` and `service_role` keys: rotate if compromised (Supabase Dashboard → Settings → API → Regenerate)
  - OAuth client secrets: rotate annually or on team member departure
  - Third-party API keys (Resend, etc.): rotate per provider's recommendations
  - **Stripe keys** (if Has Payment = yes):
    - `STRIPE_SECRET_KEY` (`sk_live_`): rotate annually or on team member departure. Stripe Dashboard → API keys → Roll key (24h grace period for old key). Full rotation: `~/.claude/workflows/security.md` § "Secret Rotation Strategy"
    - `STRIPE_WEBHOOK_SECRET` (`whsec_`): rotate annually or when changing webhook endpoints. Stripe Dashboard → Webhooks → endpoint → Roll secret
  - After rotation: update Vercel env vars → redeploy → verify app still works
  - Add a reminder to `docs/PROJECT-STATUS.md` Notes section: "Next secrets review: [date + 6 months]"

### Step 4.6 - Final UAT (User Acceptance on Production) **[ALL LEVELS — Cannot be skipped]**

The user personally tests the live production app:

- Walk the user through each core feature on the production URL
- Present a checklist for the user to verify:
  ```
  User Acceptance Test (Production):
    ⬜ Feature 1 [name]: works as expected?
    ⬜ Feature 2 [name]: works as expected?
    ⬜ Feature 3 [name]: works as expected?
    ⬜ Overall look & feel: acceptable?
    ⬜ Performance: feels fast enough?
    ⬜ Mobile experience: usable on phone?
  ```
- If user finds issues → enter hotfix workflow (see `~/.claude/commands/phase3-execution.md` § "Hotfix Workflow")
- If user approves all items → LAUNCH CONFIRMED

### Step 4.7 - Launch Checklist

Present final checklist to user:

```
Launch Checklist:
  ✅ Pre-launch testing gate passed (11/11)
  ✅ All tests passing
  ✅ Code review completed
  ✅ Merged to main
  ✅ Database migrations applied to production
  ✅ RLS policies verified on all tables
  ✅ Environment variables configured (Preview + Production)
  ✅ Deployed to production (via Preview → Verify → Promote)
  ✅ Deep smoke test passed
  ✅ Monitoring configured (Sentry + Uptime)
  ✅ CI/CD pipeline active (GitHub Actions)
  ✅ Backup strategy documented
  ✅ User acceptance test approved
  ⬜ Domain configured (user action)
  ⬜ OAuth redirect URIs updated to production domain (user action)
  ⬜ Analytics set up (user action — Google Analytics, Plausible, etc.)
  ⬜ Secrets rotation date scheduled (user action)
```

### Step 4.8 - Task Master Final Report
- Mark all tasks as done
- Display final progress tree (100%)
- Summary of project metrics (tasks completed, lines of code, etc.)

---

## Phase 5: Iteration (Post-Launch Feature Development)

> v1.0 is live. Now the product evolves. This phase REPEATS for each new version.

### When to Enter Phase 5
- User says "I want to add a new feature" after Phase 4 is done
- User reports bugs that need more than a hotfix
- User wants a v1.1, v2.0, etc.

### Hotfix Workflow (Production Emergency Fix)
Production bugs found after launch that need immediate fix — no need for full Phase 5 flow:
See `~/.claude/commands/phase3-execution.md` § "Hotfix Workflow (Post-Launch Production Bugs)".
Uses Hotfix classification pipeline: STEP 1->2->3(L1+L2+L7)->7->8. Self-Healing budget halved (L1 max 2 attempts; L1 fail -> User Escalation immediately, skip L2/L3).

### Automation Level for Phase 5

Phase 5 defaults to **Level 4 (Maintenance)** per project CLAUDE.md:
- **Sprint Review**: Always Mini Sprint Review regardless of task count (SR-1 traceability only, SR-4, SR-5 summary, SR-7). Skip SR-2 (Code Health) and SR-3 (Design System).
- **Code Review**: Max 2 agents (code-reviewer + 1 most relevant per task type).
- **Auto-suggest**: Level 4 activates when last 3 sprints had 0 L2+ self-healing events, or user explicitly sets it.
- User can override to Level 2/3 for major feature additions.

### Iteration Workflow

1. **Gather requirements**: Ask user what they want to add/change
1b. **Feature Development Guide**: Invoke `/feature-dev:feature-dev` for guided feature development
   - This skill analyzes the existing codebase, understands architecture patterns, and provides a structured development flow
   - Particularly useful for features that touch multiple layers (UI + API + DB)
   - The skill handles codebase exploration, architecture alignment, and implementation guidance automatically
2. **Update PRD** (if new scope involves 3+ user stories or changes existing acceptance criteria):
   - Decision rule: Update if adding 3+ acceptance criteria, or modifying 2+ existing user flows; skip for single bug fix or isolated enhancement
   - Read existing `docs/prd.md`
   - Add new user stories / requirements as a new section: "## v1.1 Requirements" (append, do NOT rewrite)
   - If skipping PRD update → still document the change intent in the Task Master task description
3. **Update architecture** (if needed):
   - Only if the new features require architectural changes (new services, new DB tables, etc.)
4. **Add tasks via Task Master**:
   - Use Task Master MCP to create tasks for each new feature
   - Set dependencies on existing completed tasks where appropriate
   - Run complexity analysis on new tasks
   - Validate dependencies
   - **Update `docs/TRACEABILITY.md`**: add new REQ entries for Phase 5 features, map each to new task IDs (prevents orphan tasks in traceability check)
5. **Execute**: Re-enter Phase 3 Single Task Execution Loop (STEP 0–9):
   - STEP 1: Get next task + create feature branch (`/superpowers:using-git-worktrees`)
   - STEP 2: TDD implementation (`/superpowers:test-driven-development`, with `/design-engineer:init` for UI tasks, `/implement-crud` for DB tasks)
   - STEP 3: Verification + UAT (`/superpowers:verification-before-completion`)
   - STEP 4: Red Team (`everything-claude-code:security-reviewer` for auth/API tasks)
   - STEP 5: UAT
   - STEP 6: Code review (`/pr-review-toolkit:review-pr` multi-agent)
   - STEP 7: Commit + PR + merge (`/commit-commands:commit-push-pr` → `/superpowers:finishing-a-development-branch` → `/commit-commands:clean_gone`)
   - STEP 8–9: Mark complete + continue
6. **Deploy**: Re-enter Phase 4 selectively:
   - 4.1: Pre-Launch Testing Gate (11 items) — full re-run
   - 4.2: Git cleanup
   - 4.3.0a: ~~skip~~ (platform already bound)
   - 4.3.0b: Database Migration to Production — apply new migrations + RLS check
   - 4.3.1–4.3.3: Preview → Verify → Production deploy
   - 4.4: Post-Deployment Smoke Test — verify production works
   - 4.5: Monitoring — review if new features require new alerts (e.g., payment processing → Sentry rules); skip if no new monitoring needed
   - 4.5b: CI/CD — review if new features require CI/CD changes (e.g., edge functions, new test suites); skip if pipeline unchanged
   - 4.5c: Backup — review if new DB schema changes affect backup strategy; skip if no schema changes
   - 4.6: UAT — user verifies new features on production
   - ~~4.7/4.8~~: skip (full launch checklist/report not needed for iterations)
7. **Update `docs/PROJECT-STATUS.md`**:
   - Increment the version: v1.0 → v1.1
   - Record what was added in this iteration

### Version Tracking in PROJECT-STATUS.md
```
## Version History
| Version | Date       | Summary                          |
|---------|------------|----------------------------------|
| v1.0    | 2026-01-15 | Initial launch                   |
| v1.1    | 2026-02-01 | Added social login + dark mode   |
| v1.2    | 2026-02-10 | Performance optimization + i18n  |
```

---

## Context Management (Preventing Session Overflow)

Claude Code sessions have limited context. A complex project with 20+ tasks CANNOT be completed in one session. Follow these rules:

### When to Compact
- **After completing each sprint** (not each task): Use `/everything-claude-code:strategic-compact` to summarize completed work and free context
- **After completing a Large task**: Large tasks consume significant context; compact after STEP 8
- **After Pre-Launch Gate (Step 4.1)**: 11 sub-steps consume substantial context; compact before deployment steps
- **Before starting a new phase**: Compact the previous phase's context
- **At Phase transitions** (0→1, 1→2, 2→3, 3→4): Always compact before entering next phase
- **When context usage exceeds 60%**: Proactively compact (check statusline for context indicator)

### What Ensures Continuity Across Sessions
These files are your "memory" — they survive session boundaries:
1. `docs/PROJECT-STATUS.md` — current phase, step, completion status
2. `tasks/tasks.json` — all tasks, statuses, dependencies (managed by Task Master)
3. `docs/prd.md` + `docs/architecture.md` — the "source of truth" for what to build
4. Git history — commit messages document what was already done

### Session Start Protocol
Every new session MUST follow the **Pre-flight Checklist (13 checks, numbered 0-12)** defined in project CLAUDE.md § "Pre-flight Checklist (every session start)". This includes:
1. Concurrent session check (.claude-lock)
2. Read `docs/PROJECT-STATUS.md` → extract current state + Automation Level + skill init flags
3. Check git status, SHA match, merge conflicts, orphan branches
4. Task Master consistency check
5. npm test (silent, quick)
6. Report: current phase/step/level + any anomalies
7. Ask user "Continue?"

**Quick Recovery Mode**: available when last session ended cleanly (see project CLAUDE.md for criteria).

---

## Important Rules

- NEVER skip a phase unless explicitly marked "skip if already set up" (e.g., Phase 5 skips 4.3.0a). Step 1.4 (UX Design) is the only optional step.
- ALWAYS wait for user approval at gate checks: Phase 1.5 Quality Gate (all levels), end of Phase 2 (Level 1; Level 2+ auto-approves if no issues), Phase 4.6 UAT (all levels)
- ALWAYS show progress tree after completing each task
- ALWAYS follow TDD (test first) for every implementation task
- ALWAYS verify before claiming completion
- NEVER use BMAD agents for tasks assigned to Superpowers (see ownership table)
- NEVER use Superpowers skills for tasks assigned to BMAD (see ownership table)
- On ANY error → follow the Self-Healing Protocol (auto-fix before escalating to user)
- If the user says "continue" or "next", proceed to the next task
- If the user says "pause" or "stop", save current state and stop
- If the user describes a change, update tasks via Task Master before continuing
