# Quality Gates Details

## Per-Sprint Gate (before closing sprint)

- [ ] All per-task gates passed
- [ ] Full E2E suite green (if Has UI)
- [ ] Cross-feature integration: complete E2E suite (not just new tests) — regressions = FAIL
- [ ] Performance within absolute targets AND baseline ±10%
- [ ] Sprint alignment audit clean (PRD traceability + architecture + UI consistency)
- [ ] No open Critical/High issues
- [ ] DB advisors clean (if Supabase)
- [ ] TRACEABILITY.md current
- [ ] User journey coverage: Journeys 1-4 pass
- [ ] Velocity metrics recorded

## Pre-Launch Gate (ALL must pass)

**Technical Quality:**
- [ ] All sprint gates passed
- [ ] Full E2E on production build
- [ ] Red team clean (no Critical/High)
- [ ] Performance: Core Web Vitals within targets
- [ ] Security audit clean
- [ ] Accessibility: WCAG 2.1 AA
- [ ] DB migrations consistent
- [ ] Monitoring configured

**Requirement Completeness:**
- [ ] TRACEABILITY.md: every REQ = COMPLETE (0 UNMAPPED, 0 PENDING)
- [ ] All Layer 4b verifications passed
- [ ] All user journeys tested E2E

**Production Readiness:**
- [ ] Error pages: custom 404, 500, offline
- [ ] Loading states: skeleton/spinner for all async ops
- [ ] Empty states: meaningful UI when no data
- [ ] SEO (if public): meta, og:image, sitemap, robots.txt
- [ ] GDPR (if applicable): see `~/.claude/workflows/security.md` § "GDPR Complete Compliance Checklist"
- [ ] PCI DSS (if Payment): see `~/.claude/workflows/stripe.md` § "PCI DSS Checklist"
- [ ] Secret rotation documented (see `~/.claude/workflows/security.md` § "Secret Rotation Strategy")
- [ ] Rate limiting on API endpoints
- [ ] Input validation: client AND server
- [ ] Load testing completed
- [ ] Environment parity: Preview = Production
- [ ] No debug artifacts: console.log, source maps, debug endpoints removed
- [ ] Incident Response Plan: `docs/INCIDENT-RESPONSE.md` exists

**Rollback Readiness:**
- [ ] Rollback plan documented and verified
- [ ] Rollback drill completed (see `~/.claude/WORKFLOW-REFERENCE.md` § "Rollback Drill")
- [ ] DB rollback: corrective migration tested

**On failure**: Remediation tasks → Per-Task Cycle → re-run gate. Max 2 rounds. After 2: User option A (accept risk + LAUNCH-EXCEPTIONS.md) / B (restructure) / C (abort launch).

## Post-Launch Gate (first session after production deploy)

- [ ] No error spikes (Vercel logs + console clean)
- [ ] Performance stable
- [ ] Monitoring active
- [ ] Smoke tests pass on production
- [ ] User feedback mechanism operational (if applicable)

## Phase 4.6 UAT — Consuming UAT-DEFERRED.md (Level 3/4)

When UAT was deferred during Phase 3 (Level 3/4 auto-skip), Phase 4.6 consumes the log:

```
├─ Read docs/UAT-DEFERRED.md → for each task entry:
│   ├─ Present acceptance criteria + screenshots (if UI) to user
│   ├─ User marks each as PASS / FAIL
│   ├─ FAIL → create remediation task → re-enter Per-Task Cycle
│   └─ PASS → mark as verified
├─ ALL entries PASS → UAT approved
└─ Remaining FAILs after remediation → User decision: accept risk or block launch
```
