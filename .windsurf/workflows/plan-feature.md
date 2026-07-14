---
description: Plan a new feature before coding — architecture, roadmap, file structure
---

## Input
- `docs/feature-requests/<name>.md` — feature description with requirements, constraints, and goals

## Context
- `docker-compose.yml` — current service architecture
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- All existing `Dockerfile` files — to understand service capabilities
- All existing source files — to understand current codebase structure

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh feature <feature-name>` — creates and switches to `feature/<feature-name>` branch
3. Read the input feature request file
4. Read `docker-compose.yml` to map the current service architecture
5. List all directories and key files to understand the project structure
6. Based on the feature description, produce a plan with:
   - **Feature summary** — one paragraph describing what the feature does
   - **Affected services** — which services in `docker-compose.yml` need changes
   - **New files** — list of files to create with their paths and purpose
   - **Modified files** — list of existing files that need changes
   - **Dependencies** — new packages, services, or external APIs needed
   - **Step order** — ordered list of implementation steps (one feature at a time)
   - **Quality acceptance criteria** (ISO/IEC 25010) — define measurable criteria for:
     - *Functional suitability* — what must the feature do to be considered complete?
     - *Performance efficiency* — response time targets, resource limits
     - *Security* — auth requirements, input validation, data protection
     - *Reliability* — error handling expectations, recovery behavior
     - *Maintainability* — max file size, max function length, testability requirements
   - **Traceability matrix** — map each requirement to the implementation step that fulfills it (ISO/IEC 12207)
   - **Risks** — potential issues and mitigation strategies, including security risks (ISO/IEC 27001 risk assessment)
7. Write the plan to `docs/plans/<timestamp>-<feature-name>.md`
8. The plan file is the single source of truth for the `/build-feature` workflow
9. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the plan file
10. Run `/verify-output` to check coherence of the plan file — if FAILED, fix issues before committing
11. Run `/git-commit` to commit the plan file on the feature branch and merge back to `develop`

## Output
- `docs/plans/<timestamp>-<feature-name>.md` — complete feature plan ready for implementation, with timestamp
