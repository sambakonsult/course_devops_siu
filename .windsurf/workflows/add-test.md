---
description: Add tests for a feature — unit, integration, or manual testing strategy
---

## Input
- One or more source file paths to test (e.g., `backend-symfony-api/src/Controller/UserController.php`)
- Optionally: `docs/plans/<feature-name>.md` — feature plan for context on expected behavior

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- `docker-compose.yml` — to understand service dependencies for integration tests
- Existing test files — to follow the project's testing conventions and framework

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh test <source-file-name>` — creates and switches to `test/<source-file-name>` branch
3. Read the input source file(s) to test
4. Read the feature plan if provided for expected behavior context
5. Determine test type based on the file content:
   - If the file is a single function/class with no external dependencies → unit test
   - If the file interacts with database, S3, or other services → integration test
   - If no test framework is installed → manual test checklist
6. Apply ISO/IEC 29119 test design techniques:
   - **Equivalence partitioning** — divide input data into valid/invalid classes, test one representative per class
   - **Boundary value analysis** — test at boundaries (0, 1, max, max+1, empty, null)
   - **Error guessing** — based on experience, anticipate likely errors (timeout, concurrency, encoding)
   - **State transition** — for stateful objects, test all transitions and invalid transitions
7. For unit tests:
   - Identify the public functions/methods to test
   - Write test cases covering: happy path, edge cases, error cases
   - Place test files in the appropriate test directory following project conventions
   - Use the testing framework already present in the project (do not install a new one)
   - **Coverage target (ISO 29119)** — aim for statement coverage ≥ 80%, branch coverage ≥ 70%
8. For integration tests:
   - Identify the components/services involved
   - Write tests that verify the interaction between them
   - Include setup and teardown steps
   - Test data isolation — each test must not depend on data from another test
9. For manual tests:
   - Write a numbered list of steps to reproduce and verify
   - Include the expected result for each step
10. Run the tests (if a test runner is available) and capture results
11. If tests fail, debug the test itself before debugging the code
12. **Regression testing (ISO 29119)** — if existing tests exist, run them to verify no regressions
13. Write the test trace to `docs/tests/<timestamp>-<source-file-name>.md`
14. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
15. Log the timestamp inline for each test file created and test run result
16. Run `/verify-output` to check coherence of test files and trace — if FAILED, fix critical issues before committing
17. Run `/git-commit` to commit the test files and trace on the test branch and merge back to `develop`

## Output
- `docs/tests/<timestamp>-<source-file-name>.md` — test type chosen, test cases written, test file paths, run results, with timestamp
