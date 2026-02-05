# Workflow Changelog

All changes to the Workflow system. Version numbers correspond to the template version in `templates/workflow-claude.md`.

---

## v1.4.1 (2026-02-04)

- Fix Sprint Review scaling matrix: Level 1 Standard/Large add "(no SR-6)" annotation (consistent with sprint-review.md)
- Fix .gitignore template: add `.claude/` directory (prevent Stripe and other API keys from being committed to git)
- Fix WORKFLOW-ARCHITECTURE.md: Pre-flight check count corrected from "13 items" to "14 items", Full Pre-flight corrected from "12 items" to "14 items"
- Fix new-project.md: Phase 0->1 Transition Gate reference direction corrected from "above" to "below"
- Add stripe.md security reminder: remind users to ensure `.claude/` directory is in .gitignore
- Add phase3-execution.md Sprint Review paragraph canonical source annotation (sprint-review.md is authoritative, preventing drift)
- Update WORKFLOW-ARCHITECTURE.md line counts to approximate values (prevent frequent staleness)

## v1.4 (2026-02-04)

- Add Pre-flight check 3b: template version check (project CLAUDE.md vs global template version comparison)
- Clarify Stripe MCP as conditional installation (only enabled when Has Payment = yes)
- Pre-flight total corrected to 14 (0-12 + 3b)

## v1.3 (2026-02-04)

- Compress template to routing document (~150 lines), detailed content externalized to `WORKFLOW-REFERENCE.md`
- Expand Instant Resume protocol (3 recovery modes: Instant / Quick / Full)
- Add Sandbox compatibility notes
- Add Ralph Loop -> subtask breakdown clarification (Large task expand_task followed by independent decision-execution mode for each subtask)
- Add Sprint Review Size x Level scaling matrix

## v1.2 (2026-02-04)

- Add Module Health Scan (module-level automatic evolution in Sprint Review SR-2)
- Five defense lines: capacity cap / behavior preservation / architecture sync / PRD regression gate / scope lock

## v1.1 (2026-02-04)

- Synchronize STEP 0-9 numbering, unify step references across all files
- Split reference documents into `workflows/` directory (verification, self-healing, quality-gates, sprint-review, module-health, security, stripe, parallel)
- Add Level 4 (maintenance mode) description
- Extract status bar script to `scripts/statusline.sh`

## v1.0

- Initial release
- Three-tool architecture: BMAD + Task Master + Superpowers
- Phase 0-5 project lifecycle
- 4-level self-healing protocol
- 8-layer verification pipeline
- 99 conflict routing rules
- Task classification fast path (Trivial / Small / Medium / Large / Hotfix)
- Sprint Review automated steps (SR-1 to SR-7)
- PRD requirements traceability matrix
- Checkpoint protocol (CHECKPOINT-A/B/C)
