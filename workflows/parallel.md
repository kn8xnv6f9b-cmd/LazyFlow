# Parallel Execution Reference (On-Demand Module)

Load this file when executing 2+ independent tasks in parallel.

---

## Parallel Execution Strategy

```
STEP 1 — Identify:
  Task Master get_tasks → find tasks with no mutual dependencies

STEP 2 — Validate Independence (/superpowers:dispatching-parallel-agents):
  Same file/DB table/API endpoint → FORCE sequential
  No conflicts → APPROVE parallel

STEP 3 — Execute (/superpowers:subagent-driven-development):
  Each subagent: Per-Task Steps 2-4 on separate branch
  CRITICAL: Subagents do NOT touch TRACEABILITY.md or PROJECT-STATUS.md
  Main agent monitors

STEP 4 — Sequential Merge (never parallel):
  Merge branch-1 → full test → pass=continue, fail=revert+investigate+sequential fallback
  Merge branch-2 → same logic → continue

STEP 4b — Post-Merge (main agent):
  Batch update TRACEABILITY.md
  Per task: Step 5 (UAT) per Level
  Step 6 (REVIEW) once on combined diff

STEP 5 — Cleanup: /commit-commands:clean_gone

STEP 6 — CLOSE: set_task_status → done for each → issues → progress tree → CHECKPOINT
```

**Fallback**: Any conflict → immediate sequential fallback, no retry.

**Dual failure**: If both subagents fail → revert all branches → User Escalation with combined diagnostic. Do NOT attempt sequential re-execution of both — treat as architectural issue requiring decomposition or redesign.

---

## Parallel Execution State Tracking

Track in PROJECT-STATUS.md:

```
## Active Parallel Execution
- Started: [timestamp]
- Subagent States:
  | Branch | Task ID | Status | Last Step | Last SHA |
  |--------|---------|--------|-----------|----------|
  | feat/task-5-auth | task-5 | step-3-verify | 7 | abc123 |
  | feat/task-6-dash | task-6 | step-2-implement | 4 | def456 |
- Merge Order: task-5 → task-6
- Merged So Far: none
```

On resume: verify each branch SHA → resume from last step → continue sequential merge.

---

## Independence Validation Checklist

Before approving parallel execution, verify:

- [ ] No shared source files between tasks
- [ ] No shared DB tables being modified (reads OK)
- [ ] No shared API endpoints being created/modified
- [ ] No shared configuration files
- [ ] No shared test fixtures that could conflict
- [ ] Branch names are distinct

If ANY check fails → force sequential execution.
