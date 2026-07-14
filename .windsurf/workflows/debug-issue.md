---
description: Debug an issue systematically — root cause analysis, not guessing
---

## Input
- `docs/errors/<name>.md` — error report containing: error message, stack trace, file/endpoint where the issue occurs, steps to reproduce, expected vs actual behavior

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- `docker-compose.yml` — to verify service configuration and connectivity
- The file(s) mentioned in the error report
- Any files referenced in the stack trace (imports, callers, config)

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh bugfix <name>` — creates and switches to `bugfix/<name>` branch
3. Read the input error report file
4. Read the file(s) involved in the error
5. Read any related files (imports, callers, config) referenced in the stack trace
6. Analyze the error:
   - Parse the error message and identify the type (syntax, runtime, logic, network, permission)
   - Trace the error to the specific line and function
   - Check `docker-compose.yml` for service configuration issues (wrong ports, missing depends_on, wrong env vars)
7. Form a hypothesis about the root cause — state it explicitly
8. Check for common AI mistakes:
   - Hallucinated function names or API methods that do not exist
   - Wrong import paths
   - Incorrect environment variable names
   - Missing await/async
   - Type mismatches
9. Apply a minimal fix targeting the root cause (not the symptom)
10. **Reliability (ISO 25010)** — ensure the fix also addresses fault tolerance: will the same error be handled gracefully if it occurs again?
11. Generate verification steps (test command, manual step, or browser action)
12. **Regression testing (ISO 29119)** — run existing tests to verify the fix does not break other functionality
13. If the fix is uncertain, add logging statements to gather more information rather than guessing
14. Write the debug trace to `docs/errors/<timestamp>-<name>-resolution.md`
15. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
16. Log the timestamp inline for each decision and file change
17. Run `/verify-output` to check coherence of the fix and trace — if FAILED, fix critical issues before committing
18. Run `/git-commit` to commit the fix and trace on the bugfix branch and merge back to `develop`

## Output
- `docs/errors/<timestamp>-<name>-resolution.md` — root cause hypothesis, fix applied, files changed, verification steps, with timestamp
