---
description: Review AI-generated code — understand, verify, and document what each file does
---

## Input
- `docs/features/<feature-name>/build-trace.md` — build trace listing files to review
- Alternatively, one or more source file paths passed as arguments

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- `docker-compose.yml` — to verify service names and dependencies
- Existing project files — to compare conventions

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh docs review-<feature-name>` — creates and switches to `docs/review-<feature-name>` branch
3. Read the input file(s) to identify the list of files to review
4. For each file:
   a. Read the file contents
   b. Summarize in one sentence what the file does
   c. List all imports/dependencies and what they are used for
   d. Identify any external modules or services this file depends on
   e. Flag any code that does not follow project conventions
5. Produce a dependency map showing how the reviewed files relate to each other
6. Evaluate each file against ISO/IEC 25010 quality characteristics:
   - **Functional Suitability** — is the code complete and correct for its purpose?
   - **Security (ISO 27001)** — exposed secrets, SQL injection, XSS, missing auth, insecure CORS
   - **Reliability** — missing error handling, unhandled edge cases, no fault tolerance
   - **Maintainability** — function length > 40 lines, high cyclomatic complexity, duplicated code, poor naming
   - **Performance Efficiency** — N+1 queries, unnecessary loops, blocking I/O in async code
   - **Compatibility** — wrong service names vs `docker-compose.yml`, port conflicts
   - **Portability** — hardcoded paths, environment-specific assumptions
   - **Usability** — inconsistent API response format, unclear error messages
7. Also check for AI-specific issues:
   - Hallucinated function names or API methods
   - Wrong import paths
   - Unused variables or imports
8. Categorize issues by severity:
   - **CRITICAL** — security vulnerability, code will not run, data loss risk
   - **WARNING** — code runs but violates quality criteria (maintainability, performance, reliability)
   - **INFO** — style or optimization suggestions
9. Write the review report to `docs/reviews/<timestamp>-<feature-name>.md`
10. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the review report
11. Run `/verify-output` to check coherence of the review report — if FAILED, fix issues before committing
12. Run `/git-commit` to commit the review report on the docs branch and merge back to `develop`

## Output
- `docs/reviews/<timestamp>-<feature-name>.md` — review report with file summaries, dependency map, flagged issues by severity, with timestamp
