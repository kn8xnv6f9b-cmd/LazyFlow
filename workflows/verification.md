# Verification Pipeline Details

Run applicable layers in order. **Fail-fast per layer**: if a layer fails, apply Self-Healing, re-run that layer. When running layers in parallel (L1+L2), wait for BOTH to complete before addressing failures.

```
Layer 1 — Static Analysis [ALWAYS]:
  ├─ tsc --noEmit (TypeScript type check)
  ├─ eslint . (lint; auto-fix with --fix if style-only)
  └─ npm audit --audit-level=high (critical/high = FAIL)

Layer 2 — Unit Tests [ALWAYS]:
  └─ npm test (0 failures, 0 skipped)

Layer 3 — Integration Tests [if API/DB changes]:
  └─ npm run test:integration (API, DB, RLS tests)

Layer 4 — E2E Tests [if UI changes]:
  └─ /everything-claude-code:e2e (Playwright)

Layer 4b — Functional Acceptance Verification [ALWAYS]:
  ├─ For each acceptance criterion: test → PASS/FAIL/PARTIAL + evidence
  ├─ Cross-reference with PRD: MATCH/DEVIATED/MISSING
  │   ├─ DEVIATED → flag for user decision (fix or update PRD)
  │   └─ MISSING → fail → loop back to Step 2
  └─ Update TRACEABILITY.md status

Layer 5 — Visual Verification [if UI changes]:
  ├─ Playwright MCP: browser_navigate → browser_take_screenshot
  └─ Compare with baseline or establish new

Layer 6 — Performance [per Sprint or significant changes]:
  ├─ Chrome DevTools MCP: performance trace
  ├─ Absolute targets: LCP < 2.5s, INP < 200ms, CLS < 0.1, FCP < 1.8s, TTFB < 800ms
  ├─ Bundle: JS < 200KB gzipped (warn at 150KB)
  ├─ Relative: flag if > 10% regression from baseline
  └─ Record values in PROJECT-STATUS.md

Layer 7 — Security [if auth/input/API/data]:
  ├─ Supabase MCP get_advisors type="security" [if Supabase, always run for security tasks]
  ├─ Chrome DevTools MCP: console + network (check leaked errors/secrets) [if frontend]
  ├─ OWASP Top 10 checklist
  └─ HTTP Security Headers check (see `~/.claude/workflows/security.md` § "HTTP Security Headers Checklist")

Layer 8 — Accessibility [if UI changes]:
  ├─ Playwright MCP: browser_evaluate (axe-core audit)
  ├─ ARIA labels, keyboard navigation, color contrast
  └─ WCAG 2.1 AA compliance
```

**Parallel optimization**: L1+L2 parallel → L3 → L4 → L4b sequential → L5 → L6 ALONE (trace locks DevTools) → L7+L8 parallel.

## Applicability Matrix

| Task Type | L1 | L2 | L3 | L4 | L4b | L5 | L6 | L7 | L8 |
|---|---|---|---|---|---|---|---|---|---|
| UI component | ✅ | ✅ | — | ✅ | ✅ | ✅ | per sprint | — | ✅ |
| API endpoint | ✅ | ✅ | ✅ | — | ✅ | — | per sprint | ✅ | — |
| DB schema/migration | ✅ | ✅ | ✅ | — | ✅ | — | — | ✅ | — |
| Auth/login flow | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | — | ✅ | ✅ |
| Business logic (no UI) | ✅ | ✅ | if API | — | ✅ | — | — | if input | — |
| Refactor/cleanup | ✅ | ✅ | if API | if UI | ✅ | — | — | — | — |
| Config/env changes | ✅ | ✅ | — | — | ✅ | — | — | ✅ | — |
| Payment/billing | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | — | ✅ | ✅ |

"per sprint" = at Sprint Review. "—" = skip. "if X" = conditional.
