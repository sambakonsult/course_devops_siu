---
description: Fix a bug by sharing the right context with AI — no new problems while fixing old ones
---

## Input
- `docs/errors/<name>.md` — error report containing: full error message/stack trace, file and line number, expected vs actual behavior

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- The file containing the error
- Any files referenced in the stack trace
- `docker-compose.yml` — if the error involves service connectivity or configuration

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Determine branch type from the error report:
   - If the report contains "urgent", "production", or "hotfix" → run `bash scripts/git-flow-branch.sh hotfix <name>` (branches from `main`)
   - Otherwise → run `bash scripts/git-flow-branch.sh bugfix <name>` (branches from `develop`)
3. Read the input error report file
4. Read the file containing the error
5. Read any files referenced in the stack trace
6. Identify the root cause (do not patch symptoms)
7. Before applying any fix, document in the output trace:
   - Root cause in one sentence
   - Fix description in one sentence
   - Potential side effects on other parts of the codebase
8. Apply the minimal fix — do not refactor unrelated code in the same edit
9. **Reliability (ISO 25010)** — ensure the fix prevents recurrence: add error handling or input validation at the appropriate boundary
10. After the fix, document:
    - Exactly what changed (file, line, before/after)
    - Confirmation that no other files were affected
    - Verification test to run
11. **Regression testing (ISO 29119)** — run existing tests to verify the fix does not introduce regressions
12. Rules:
    - Do NOT change more than necessary to fix the bug
    - Do NOT add new dependencies
    - Do NOT rename variables or refactor while fixing
    - If the fix requires a larger change, write a separate proposal in the output trace
13. Write the fix trace to `docs/errors/<timestamp>-<name>-fix.md`
14. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
15. Log the timestamp inline for the fix application and each file change
16. Run `/verify-output` to check coherence of the fix and trace — if FAILED, fix critical issues before committing
17. Run `/git-commit` to commit the fix and trace on the bugfix/hotfix branch and merge back to the correct target (`develop` for bugfix, `main` + `develop` for hotfix)

## Output
- `docs/errors/<timestamp>-<name>-fix.md` — root cause, fix applied, exact diff, side effects analysis, verification test, with timestamp
