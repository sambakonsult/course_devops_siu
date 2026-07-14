---
description: Update all existing workflows when the workflow convention changes
---

## Input
- `docs/workflow-convention-updates/<name>.md` — description of the convention change with: what changed, why, and the new pattern to apply

## Context
- `docs/WORKFLOW-CONVENTION.md` — current workflow conventions (to be updated if the convention itself changed)
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- All existing workflow files in `.windsurf/workflows/` — to be updated

## Process
1. Read the input convention change description file
2. Read `docs/WORKFLOW-CONVENTION.md` to understand the current convention
3. List all workflow files in `.windsurf/workflows/`
4. Read every workflow file
5. For each workflow file:
   a. Identify which sections need updating based on the convention change
   b. Apply the change while preserving the workflow's specific logic
   c. Do NOT change the workflow's core behavior — only update the convention-dependent parts
   d. Log the timestamp inline for each file modified
   e. **ISO 9001 change management** — document the before/after for each change, ensure backward compatibility
6. Update `docs/WORKFLOW-CONVENTION.md` itself if the convention document needs to reflect the change
7. **ISO 9001 consistency verification** — verify all workflow files are consistent with the updated convention:
   - Every workflow references `docs/QUALITY-REFERENCE.md` in Context
   - Every workflow applies the relevant ISO quality criteria in its Process
   - Every workflow has `/verify-output` before `/git-commit`
   - Every workflow has Git Flow pre-flight checks as steps 1-2
8. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
9. Write the update trace to `docs/workflow-proposals/<timestamp>-convention-update.md`

## Output
- `docs/workflow-proposals/<timestamp>-convention-update.md` — convention change description, list of files updated, before/after summary per file, consistency verification, with timestamp
- Updated `.windsurf/workflows/*.md` files
- Updated `docs/WORKFLOW-CONVENTION.md` if needed
