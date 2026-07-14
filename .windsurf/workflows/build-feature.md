---
description: Build a single feature incrementally — one step at a time, no spaghetti code
---

## Input
- `docs/plans/<feature-name>.md` — feature plan produced by `/plan-feature`

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- All files referenced in the plan's "New files" and "Modified files" sections
- Existing source files in the affected services — to understand conventions

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh feature <feature-name>` — creates and switches to `feature/<feature-name>` branch
3. Read the input plan file from `docs/plans/`
4. Read the existing codebase structure to understand conventions
5. For each step in the plan's "Step order":
   a. Create or modify the file specified in the step
   b. Follow the conventions of existing files in the same directory
   c. Do not exceed 300 lines per edit
   d. Do not add unused imports or dependencies
   e. Do not mix unrelated concerns in the same file
   f. **Functional correctness (ISO 25010)** — verify every function name and import against the actual API
   g. **Security (ISO 27001)** — validate all user inputs, use parameterized queries, never hardcode secrets
   h. **Reliability (ISO 25010)** — add error handling for any operation that can fail (DB, network, file I/O)
   i. **Maintainability (ISO 25010)** — functions ≤ 40 lines, descriptive names, no magic numbers
   j. **Traceability (ISO 12207)** — log which plan step and requirement each file fulfills
6. After all steps are completed:
   a. Run any available linter or type checker
   b. List all changes made (file, purpose, lines added/modified)
   c. Generate manual testing steps based on the feature behavior
   d. Verify all quality acceptance criteria from the plan are met — list any gaps
7. Write the build trace to `docs/features/<feature-name>/<timestamp>-build-trace.md`
8. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
9. Log the timestamp inline for each file created or modified
10. Run `/verify-output` to check coherence of all created/modified files — if FAILED, fix critical issues before committing
11. Run `/git-commit` to commit all changes on the feature branch and merge back to `develop`

## Output
- `docs/features/<feature-name>/<timestamp>-build-trace.md` — complete trace of files created, decisions made, testing steps, with timestamps
- All source files specified in the plan
