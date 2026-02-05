# Update Workflow Template

Update the current project's CLAUDE.md to the latest workflow template version while preserving project-specific additions.

---

## Steps

1. **Verify project context**:
   - Check that `CLAUDE.md` exists in the current project root
   - Check that it contains `<!-- WORKFLOW-TEMPLATE-START` marker — if not, STOP and inform user: "This project does not use the workflow template. Run `/new-project` to set up a workflow project."

2. **Extract project-specific content**:
   - Read the current project `CLAUDE.md`
   - Extract everything AFTER `<!-- WORKFLOW-TEMPLATE-END -->` — this is the project-specific content (including `## Project-Specific Additions` and any content below it)
   - Store this content for re-insertion

3. **Read latest template**:
   - Read `~/.claude/templates/workflow-claude.md`
   - Extract the template version from the `WORKFLOW-TEMPLATE-START` marker

4. **Compare versions**:
   - Compare the version in the project's CLAUDE.md with the template version
   - If versions match, inform user: "The template is already up to date (vX.X). No update needed."
   - If versions differ (or no version found in project), proceed with update

5. **Merge and write**:
   - Take the full content of `~/.claude/templates/workflow-claude.md` (template part)
   - Append the preserved project-specific content after `<!-- WORKFLOW-TEMPLATE-END -->`
   - Write the merged content to `<project-root>/CLAUDE.md`

6. **Verify and report**:
   - Read the first 5 lines of the updated CLAUDE.md to confirm the new version marker
   - Show diff summary: old version → new version
   - Remind user: "Please run `git diff CLAUDE.md` to see the full changes, then commit."
