# Self-Healing Protocol Details

Each level has an independent budget. No cumulative limit — levels are self-contained.

## Level 1 — Auto-Fix (max 3 attempts)

```
├─ Lint errors → eslint --fix → re-run Layer 1
├─ Type errors → everything-claude-code:build-error-resolver agent → re-run Layer 1
├─ Import errors → auto-resolve → re-run Layer 1
├─ Test failures → analyze error → targeted fix → re-run Layer 2
├─ Dependency issues → npm install → re-run
├─ Simple merge conflicts → auto-resolve → verify
└─ After fix: re-run the FAILED verification layer only
```

## Level 2 — Deep Investigation (max 2 attempts)

```
├─ /superpowers:systematic-debugging (structured root cause analysis)
├─ git diff HEAD~3 → identify what broke
├─ Compare with checkpoint.git_sha
├─ Context7 MCP: look up error in library docs
├─ Chrome DevTools MCP: list_console_messages (runtime errors)
├─ Supabase MCP get_logs: DB errors, slow queries, RLS violations (if Supabase)
├─ GitHub MCP search_code: find similar patterns/fixes in codebase or related repos
├─ Try: revert specific breaking change, apply alternative
└─ After fix: re-run FULL verification pipeline
```

## Level 3 — Rollback & Pivot (max 1 attempt)

```
├─ git stash push -m "L3-partial-[task-id]-[timestamp]"
├─ git checkout [last checkpoint SHA]
├─ /architecture-decision-records: document WHY original approach failed
├─ Design MINIMAL alternative (smallest change that unblocks)
├─ If works → re-run FULL pipeline
└─ If not → full re-implement from Step 2 → FULL pipeline
```

## Level 4 — User Escalation (terminal)

```
├─ Generate diagnostic: attempts + errors + root cause + alternatives
├─ Present to user, ask for direction
├─ User provides direction → reset L1-L3 budgets → L1 with new constraints
└─ Meta-limit: 3rd L4 → DEFER or DECOMPOSE
```

**Self-Healing Log format** (in PROJECT-STATUS.md):
```
| Timestamp | Task | Level | Trigger | Resolution |
|---|---|---|---|---|
| 2026-01-15T10:30 | task-5 | L1 | Type error in api.ts | Auto-fixed missing import |
```

Rotate to `docs/self-healing-log-sprint-N.md` at Sprint Review. Keep last 20 entries.

## Error Recovery Decision Matrix

| Error Class | L1 Action | Escalation Trigger |
|---|---|---|
| Build (tsc) | `build-error-resolver` agent | 3 fixes fail |
| Build (eslint) | `eslint --fix` | Auto-fix can't resolve |
| Test (unit) | Analyze error → targeted fix | Same test fails 3× |
| Test (E2E) | Update selectors, add waits | App won't start |
| Test (integration) | Check migration, update test | Schema mismatch |
| Merge conflict | Auto-resolve if trivial | >3 hunks |
| Deploy | Check Vercel logs, fix config | Infrastructure issue |
| Red team finding | Patch directly | Architecture change needed |
| PR review blocking | Fix per feedback | Architectural disagreement |
| `next_task` empty | Check blockers → resolve or close Sprint | Circular dependency |
| Checkpoint corrupted | Reconstruct from git + Task Master | Both inconsistent |
| Session crash (parallel) | Detect orphan branches, verify state | Multiple conflicts |
| npm audit vuln | `npm audit fix` | Breaking change in fix |
| MCP unreachable | Skip step, use fallback | Required MCP down |
| Ralph Loop no convergence | Proceed to Verify → Self-Healing | Max iterations + Verify fails |

## Closed-Loop Quality Flow

```
Code (TDD/Ralph) → Verify → Pass? ──Yes──→ Red Team → Pass? ──Yes──→ Review → Pass? ──Yes──→ Merge → Regression? ──No──→ ✅ Next
         │                        │                        │                          │
        No                       No                      Yes                        Yes
         ↓                        ↓                        ↓                          ↓
    Self-Heal              Fix + Re-verify           Fix + Re-verify          Revert + Investigate
```

No finding is ever dropped: immediate fix OR tracked GitHub issue.
