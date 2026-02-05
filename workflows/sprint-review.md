# Sprint Review Details

## Sprint Review Scaling

| Sprint Size | Criteria | Run These Steps |
|-------------|----------|-----------------|
| **Mini** (≤3 tasks) | SR-1 (traceability check only, skip architect agent), SR-4, SR-5 (summary only), SR-7 | Skip SR-2, SR-3, SR-6 |
| **Standard** (4-8 tasks) | All SR-1 through SR-7 | Full review |
| **Large** (>8 tasks) | All SR-1 through SR-7 + deep architecture review + cross-feature integration test | Extra depth |

Level 4 (Maintenance): always use Mini regardless of task count.

### Sprint Size x Automation Level Quick Lookup

Use this table to determine exactly which SR steps run:

| | Level 1 | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|
| **Mini** (<=3 tasks) | SR-1(trace),4,5(summary),7 | SR-1(trace),4,5(summary),7 | SR-1(trace),4,5(summary),7 | SR-1(trace),4,5(summary),7 |
| **Standard** (4-8) | SR-1~7 (no SR-6) | SR-1~7 (SR-6 user demo) | SR-1~7 (no pause) | Mini rules |
| **Large** (>8) | SR-1~7 + deep audit (no SR-6) | SR-1~7 + SR-6 + deep audit | SR-1~7 + deep audit (no pause) | Mini rules |

**Key**: SR-6 (User Demo) only runs at Level 2 for Standard/Large sprints. Level 1 reviews per-task (no Sprint demo needed). Level 3/4 defers user review. Level 4 always forces Mini rules.

## SR-1 — Sprint Alignment Audit

For **Mini Sprints**: run PRD Traceability Check only (skip architect agent + design audit).

```
├─ everything-claude-code:architect agent: architecture compliance [Standard/Large only]
├─ PRD Traceability Check (bidirectional):
│   ├─ For each sprint task: verify REQ mapping exists
│   ├─ For each sprint REQ: verify status = COMPLETE
│   ├─ Classify: ✅ COMPLETE | 🔶 PARTIAL | ❌ UNMAPPED | 🔀 DEVIATED
│   └─ BLOCK sprint closure if ❌ UNMAPPED exists
├─ /design-engineer:audit (if Has UI) [Standard/Large only]
├─ Playwright MCP: browser_evaluate (axe-core a11y audit) (if Has UI) [Standard/Large only]
├─ Drift → auto-create corrective tasks (GitHub issue for tracking)
├─ 🔀 DEVIATED → ask user: accept deviation or fix?
└─ Max 2 correction rounds per Sprint
```

## SR-2 — Code Health

```
├─ everything-claude-code:refactor-cleaner agent → report only
│   ├─ Simple (unused imports, dead vars): auto-fix + commit
│   └─ Complex refactors: create tasks for next Sprint
├─ /everything-claude-code:continuous-learning
├─ /superpowers:writing-skills (if repeating patterns → /document-skills:skill-creator)
├─ Supabase MCP get_advisors (if Supabase)
└─ Chrome DevTools performance trace vs baseline (if UI)
```

## SR-3 — Design System (if Has UI)

```
├─ /design-engineer:extract → system.md
└─ /design-engineer:status
```

## SR-4 — Documentation

```
├─ everything-claude-code:doc-updater agent
├─ /claude-md-management:revise-claude-md (every sprint)
├─ [Phase transitions only]: /claude-md-management:claude-md-improver + /document-skills:doc-coauthoring
└─ Update PROJECT-STATUS.md with sprint summary
```

## SR-5 — Velocity Report

```
Sprint [N] Summary:
├── Tasks: X/Y completed (complexity-weighted by Step 1 classification: trivial=0.5, small=1, medium=2, large=3, hotfix=1; use initial classification, not reclassification)
├── Velocity trend: current vs 3-sprint rolling average
├── Self-healing: A×L1, B×L2, C×L3, D×L4
├── Red team: X total (Y fixed, Z deferred)
├── Test coverage: XX% (±X%)
├── Build success rate: XX%
├── Performance: [baseline comparison]
├── DB health: [Supabase advisor summary] (if Supabase)
├── Stripe health: webhook reachable + delivery verified (if Payment)
└── Secret age check: flag secrets past rotation schedule (see workflows/security.md)
For Mini Sprints: summary only (tasks + velocity + self-healing). Skip performance/DB/Stripe unless relevant.
Record: Sprint [N] Gate: PASS/FAIL + timestamp + deferred items
```

## SR-6 — User Demo (Level 2 only; skip for Level 3/4 and Mini Sprints)

```
├─ /document-skills:webapp-testing: demo sprint features
├─ Ask: "Do all features in Sprint [N] meet your expectations?"
└─ Adjustments → create tasks → re-enter execution loop
```

## SR-7 — Context Management (ALWAYS, runs LAST)

```
├─ Write final CHECKPOINT (include sprint gate result)
└─ /everything-claude-code:strategic-compact
```

**Loop-breaker rules**: Corrective tasks don't trigger new Sprint Review. Max 2 correction rounds. Final Sprint: must fix Critical/High; may defer Medium/Low to Phase 5.

**Phase 5 Sprint Review**: Always use Level 4 (Maintenance) rules — Mini Sprint Review regardless of task count. Skip SR-2/SR-3. Max 2 review agents (code-reviewer + 1 most relevant). Automation Level 4 activation: user explicitly sets, or auto-suggest when last 3 sprints had 0 L2+ self-healing events.
