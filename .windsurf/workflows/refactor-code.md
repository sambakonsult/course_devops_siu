---
description: Refactor AI-generated code — modular, maintainable, consistent naming
---

## Input
- One or more source file paths to refactor (e.g., `backend-symfony-api/src/Controller/UserController.php`)

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- Existing files in the same directory — to follow naming and structural conventions
- Existing test files — to verify behavior is unchanged after refactoring


## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh refactor <file-name>` — creates and switches to `refactor/<file-name>` branch
3. Read the input file(s) to refactor
4. Read existing files in the same directory to understand conventions
5. Identify code smells (ISO/IEC 25010 Maintainability):
   - Functions longer than 40 lines
   - Files longer than 200 lines
   - Duplicated code blocks (violates Reusability)
   - Inconsistent naming (camelCase vs snake_case mixed, violates Analysability)
   - God objects/classes doing too many things (violates Modularity)
   - Missing or misleading variable names (violates Analysability)
   - High cyclomatic complexity (> 10 per function, violates Modifiability)
   - Tight coupling between modules (violates Modularity)
   - Missing dependency injection (violates Testability)
6. Produce a refactoring plan:
   - List each change with the reason
   - Order changes from lowest risk to highest risk
7. Apply all refactoring changes:
   - Make each change sequentially
   - Do not change behavior — refactoring is structural only
   - Do not add new features during refactoring
   - Do not delete tests — if a test breaks, the refactoring changed behavior, revert immediately
   - Keep the diff minimal and reviewable
8. After all changes:
   a. Run existing tests to verify behavior is unchanged
   b. If no tests exist, generate manual verification steps
   c. List all changes made in a summary
9. Write the refactoring trace to `docs/refactors/<timestamp>-<file-name>.md`
10. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
11. Log the timestamp inline for each refactoring change applied
12. Run `/verify-output` to check coherence of refactored files and trace — if FAILED, fix critical issues before committing
13. Run `/git-commit` to commit the refactored code and trace on the refactor branch and merge back to `develop`

## Output
- `docs/refactors/<timestamp>-<file-name>.md` — code smells identified, refactoring plan, changes applied, test/verification results, with timestamp
