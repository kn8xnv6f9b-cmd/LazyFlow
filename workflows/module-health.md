# Module Health Scan

Per-module automatic evolution mechanism. Runs during Sprint Review SR-2 (Code Health).

## Module Discovery

A "module" = any top-level directory under `src/` with ≥3 source files. Examples: `src/auth/`, `src/api/`, `src/components/`, `src/lib/`.

**Customization**: Users can define custom module boundaries in `docs/PROJECT-STATUS.md` → Module Health table. If a custom list exists, use it; otherwise auto-discover.

## Metrics (all automated via CLI)

| Metric | Command | Warning Threshold | Critical Threshold |
|--------|---------|-------------------|--------------------|
| File count | `find src/<mod> -name "*.ts" -o -name "*.tsx" \| wc -l` | >20 | >40 |
| Total lines | `wc -l` across module files | >2000 | >4000 |
| Max file size | largest file in module | >300 lines | >500 lines |
| Cyclomatic complexity | `npx eslint --rule 'complexity: [warn, 10]' src/<mod>/` | avg >8 | avg >12 |
| Test coverage | test runner JSON output filtered by module path | <70% | <50% |
| Self-healing incidents | count from PROJECT-STATUS.md Self-Healing Log for this module's files | >2/sprint | >4/sprint |
| Change churn | `git log --stat --since="<sprint-start>" -- src/<mod>/` | informational only | — |

**Complexity fallback**: If eslint complexity rule unavailable, count functions >50 lines as proxy.

## Scoring

| Grade | Criteria | Auto-Action |
|-------|----------|-------------|
| A (90-100) | 0 warnings, 0 critical | None |
| B (70-89) | 1-2 warnings, 0 critical | None |
| C (50-69) | 3+ warnings OR 1 critical | Create **assessment** task in Task Master |
| D (30-49) | 5+ warnings OR 2+ critical | Create **refactoring** task (medium priority) |
| F (<30) | Most metrics critical | Create **refactoring** task (high priority) + user alert |

**Scoring formula**: Start at 100. Each warning = -10. Each critical = -20. Floor at 0.

## Auto-Task Rules

1. **Score drops A/B → C**: Create task: `refactor: assess module <name> health (score: C)`
   - Task type: Small, classification: refactor
   - Description includes specific metrics that triggered the drop
2. **Score drops to D/F**: Create task: `refactor: improve module <name> health (score: D/F)`
   - Task type: Medium, requires `expand_task` decomposition
   - Include all failing metrics + suggested improvements
3. **Same module at D/F for 2+ consecutive sprints**: Escalate to user:
   - "Module `<name>` has been at D/F health for 2 consecutive Sprints. Recommend prioritizing refactoring. Create a dedicated Sprint?"
4. **Score improves C → A/B**: Mark related assessment/refactoring tasks as obsolete (user confirms close)
5. **New module detected** (first appearance): Initialize with score A, establish baseline

## Trend Tracking

| Symbol | Meaning |
|--------|---------|
| ↑ | Score improved since last sprint |
| → | Score unchanged |
| ↓ | Score dropped since last sprint |
| 🆕 | New module (first sprint) |

## PROJECT-STATUS.md Table Format

Add to `docs/PROJECT-STATUS.md` under Phase 3 section:

```markdown
## Module Health (updated at Sprint Review)
| Module | Files | Lines | Complexity | Coverage | SH Incidents | Score | Trend |
|--------|-------|-------|------------|----------|--------------|-------|-------|
| auth | 8 | 620 | avg 4.2 | 85% | 0 | A | → |
| api | 12 | 1100 | avg 6.8 | 72% | 1 | B | ↓ |
| components | 15 | 1800 | avg 5.1 | 68% | 3 | C | ↓ |

Last scan: Sprint 3 (2026-02-04)
Auto-created tasks: #42 (assess components health)
```

## Integration with Existing Mechanisms

- **refactor-cleaner** (SR-2): Existing dead code scan remains project-wide. Module Health adds per-module metrics on top.
- **architect agent** (SR-1): Architecture alignment remains project-wide. Module Health focuses on internal module quality.
- **continuous-learning**: When a module improves from D→B, extract the refactoring patterns via `continuous-learning` for reuse.
- **Self-Healing Log**: Module Health reads incident counts from this log, creating a feedback loop (errors → score drop → refactoring task → fewer errors → score recovery).

## Drift Prevention (CRITICAL)

Optimization must NEVER change product behavior or derail delivery. These rules are non-negotiable:

### 1. Sprint Capacity Cap

Auto-created refactoring tasks MUST NOT exceed **20% of Sprint points** (by complexity weight: trivial=0.5, small=1, medium=2).

- If cap is reached, excess refactoring tasks are **deferred** to next Sprint (not dropped)
- Feature/PRD tasks ALWAYS have priority over refactoring tasks
- User can override cap: "Allow more refactoring in this Sprint"

### 2. Behavior Preservation Constraint

Every refactoring task has an implicit acceptance criterion: **zero behavior change**.

- **Before refactoring**: snapshot full test suite results (test count + pass count + coverage)
- **After refactoring**: re-run full test suite. Requirements:
  - Same number of tests (no test deletions allowed)
  - Same pass rate (no new failures)
  - Coverage ≥ pre-refactoring level
- **If a test must change** (e.g., internal API signature changed): the test must validate the SAME user-facing behavior, just through a different code path. Document the reason in commit message.
- **Violation** = FAIL → Self-Healing → revert refactoring → investigate

### 3. Architecture Sync

If refactoring changes module boundaries (split, merge, rename, move):
- Update `docs/architecture.md` → file structure section
- If the change contradicts an existing ADR → create new ADR documenting the evolution
- `architect` agent verification at STEP 3 catches undocumented structural changes

### 4. PRD Regression Gate

After ANY refactoring task completes STEP 3 verification:
- Re-verify acceptance criteria for **all PRD requirements that touch the refactored module**
  - Use `docs/TRACEABILITY.md` to find which REQs map to tasks that modified files in this module
  - Each affected REQ must still be COMPLETE (not regressed to PARTIAL/PENDING)
- If ANY REQ regresses → Self-Healing L1 → fix → re-verify
- This check is ADDITIONAL to the standard STEP 3 pipeline (not a replacement)

### 5. Optimization Scope Lock

Refactoring tasks must stay within their declared scope:
- Task description defines which module(s) are in scope
- Changes to files OUTSIDE the declared module → FAIL (unless dependency requires it, documented in PR)
- No "while I'm here" improvements to adjacent code — create a separate task if needed

## Context Budget

Module Health Scan is designed to be lightweight:
- **CLI commands**: ~30 seconds for a typical project (parallelizable)
- **Output**: Single table in PROJECT-STATUS.md (~5-10 lines)
- **Auto-tasks**: Max 2 auto-created tasks per Sprint (prevent task explosion)
- **Skip rule**: If project has <3 modules, skip Module Health Scan entirely
