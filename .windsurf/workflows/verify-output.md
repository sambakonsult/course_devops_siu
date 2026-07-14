---
description: Verify workflow output — metacognition step, checks coherence of files created or modified by the preceding workflow
---

## Input
- The trace file produced by the workflow that just ran (e.g., `docs/features/<feature-name>/<timestamp>-build-trace.md`)
- All files created or modified by that workflow (listed in the trace)

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `docker-compose.yml` — to verify service names and connectivity references
- Existing project files — to verify imports, namespaces, and conventions

## Process
1. Read the trace file from the preceding workflow to identify all files created or modified
2. Read every file listed in the trace
3. For each file, check against ISO/IEC 25010 quality characteristics:
   a. **Functional Correctness** — do all import paths resolve? Do function names exist in referenced modules? (hallucination check)
   b. **Functional Completeness** — are all files listed in the trace present? Any missing steps?
   c. **Security (ISO 27001)** — hardcoded secrets, SQL injection, missing auth checks, insecure CORS
   d. **Reliability** — error handling present for operations that can fail (DB, network, file I/O)
   e. **Maintainability — Analysability** — descriptive names, no magic numbers, clear structure
   f. **Maintainability — Modularity** — single responsibility per file, no god classes
   g. **Maintainability — Testability** — dependency injection used, no hidden static state
   h. **Performance Efficiency** — no N+1 queries, no unnecessary loops, no blocking I/O in async code
   i. **Compatibility** — service names match `docker-compose.yml`, port mappings correct
   j. **Portability** — no hardcoded paths, no environment-specific assumptions
   k. **Convention compliance** — naming, structure, and style follow project conventions
   l. **Traceability (ISO 12207)** — can each file be traced back to a plan step or requirement?
4. Categorize issues by severity (ISO 25010 quality gate):
   - **CRITICAL** — blocks commit: hallucinated functions, missing imports, security vulnerabilities, missing error handling on critical paths, incomplete deliverables
   - **WARNING** — does not block but must be documented: maintainability issues, performance concerns, convention violations
   - **INFO** — suggestions: reusability improvements, style optimizations, audit logging opportunities
5. If any CRITICAL issues are found:
   a. Mark the verification as **FAILED**
   b. List all critical issues with file, line, and description
   c. Do NOT proceed to `/git-commit` — the workflow must fix the issues first
6. If no CRITICAL issues are found:
   a. Mark the verification as **PASSED**
   b. List any warnings and info items for future reference
7. Write the verification report to `docs/verifications/<timestamp>-<workflow-name>.md` containing:
   - **Verification status** — PASSED or FAILED
   - **Files verified** — list of files checked
   - **Critical issues** — list (empty if none)
   - **Warnings** — list (empty if none)
   - **Info** — list (empty if none)
8. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the verification report
9. Log the timestamp inline for each file verified

## Output
- `docs/verifications/<timestamp>-<workflow-name>.md` — verification report with status, files checked, issues by severity, with timestamp

## Note
This workflow is called automatically at the end of every workflow, before `/git-commit`. It is the **metacognition step** — the AI evaluates its own work before declaring it done. If verification fails, the workflow must fix critical issues and re-run verification before committing.
