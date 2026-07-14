# Workflow Convention

## Principle

Workflows are **decisional**, not interactive. They take file(s) as input, make decisions automatically, and write output to `/docs` for traceability.

## Structure

Every workflow follows this pattern:

```
---
description: <short description>
---

## Input
- `<file>` — what the file contains

## Context
- Files the workflow reads automatically to understand the project

## Process
1. Run `bash scripts/git-flow-check.sh` — pre-flight check, STOP if exit code 1
2. Run `bash scripts/git-flow-branch.sh <type> <name>` — create the Git Flow branch
3. Read input file(s)
4. Read context files
5. Make decisions based on input
6. Execute the action
7. Write trace to /docs with timestamp
8. Run `/verify-output` — metacognition step, check coherence of all files created/modified — if FAILED, fix critical issues before committing
9. Run `/git-commit` — commit, merge back to develop/main, delete branch

## Output
- `docs/<category>/<timestamp>-<name>.md` — what was done, decisions made, files changed, timestamp
```

## Timestamp Convention

All tracked actions and output files must include a timestamp.

- **Filename format:** `YYYY-MM-DDTHH-MM-SS` (colons replaced with hyphens for filesystem compatibility)
  - Example: `docs/reviews/2026-07-13T14-22-05-user-auth.md`
- **Content format:** ISO 8601 `YYYY-MM-DDTHH:MM:SSZ` (UTC)
  - Example: `**Timestamp:** 2026-07-13T14:22:05Z`
- Every trace file must start with a `**Timestamp:**` line on the first line after the title
- Every step in a trace that modifies a file or makes a decision must log the timestamp inline
- The timestamp is generated at the moment the workflow starts and reused throughout the trace

## Usage

Invoke a workflow with file arguments:

```
/plan-feature docs/feature-requests/user-auth.md
/build-feature docs/plans/user-auth.md
/add-test docs/features/user-auth/UserController.php
/debug-issue docs/errors/2026-07-13-db-connection.md
/fix-bug-with-context docs/errors/2026-07-13-db-connection.md
/review-generated-code docs/sessions/2026-07-13-health-endpoint.md
/refactor-code backend-symfony-api/src/Controller/UserController.php
/git-commit
```

## Directory Structure

```
docs/
├── WORKFLOW-CONVENTION.md    # this file
├── QUALITY-REFERENCE.md      # ISO quality criteria reference
├── feature-requests/         # input: feature descriptions from stakeholders
├── plans/                    # output of /plan-feature
├── features/                 # output of /build-feature (per-feature trace)
├── errors/                   # input/output for /debug-issue and /fix-bug-with-context
├── reviews/                  # output of /review-generated-code
├── refactors/                # output of /refactor-code
├── tests/                    # output of /add-test
├── commits/                  # output of /git-commit
├── verifications/            # output of /verify-output (metacognition step)
├── initializations/          # output of /init-projects
├── chat-exports/             # input for /propose-workflow
├── workflow-proposals/       # output of /propose-workflow
├── docker-services/          # output of /add-docker-service
└── workflow-convention-updates/ # input for /update-workflows
```

## Git Flow Convention

All workflows that modify code follow Git Flow. Branch management is handled by two scripts to keep workflows focused on their action.

### Branch Types

| Branch | From | Merge to | Workflow type |
|---|---|---|---|
| `feature/<name>` | `develop` | `develop` | `/plan-feature`, `/build-feature`, `/add-docker-service` |
| `bugfix/<name>` | `develop` | `develop` | `/debug-issue`, `/fix-bug-with-context` (non-urgent) |
| `hotfix/<name>` | `main` | `main` + `develop` | `/fix-bug-with-context` (urgent/production) |
| `refactor/<name>` | `develop` | `develop` | `/refactor-code` |
| `test/<name>` | `develop` | `develop` | `/add-test` |
| `docs/<name>` | `develop` | `develop` | `/review-generated-code` |

### Scripts

- **`scripts/git-flow-check.sh`** — pre-flight check (no args). Verifies: clean working tree, on `develop` or `main`, no unmerged workflow branches. Exit 0 = safe, exit 1 = blocked.
- **`scripts/git-flow-branch.sh`** — branch creation (`<type> <name>`). Creates branch from correct base, switches to it. Outputs branch name on stdout.

### Rules

1. **No workflow starts if the working tree is dirty** — `git-flow-check.sh` will block
2. **No feature starts if another feature is in progress** — unmerged branches block the check
3. **Every workflow creates its own branch** — no direct commits to `develop` or `main`
4. **Every workflow merges back after completion** — `/git-commit` handles commit + merge + branch deletion
5. **Hotfixes branch from `main`** and merge to both `main` and `develop`
6. **All merges use `--no-ff`** to preserve branch history

## Rules

- **No user interaction (with one exception)** — workflows read files and make decisions autonomously. The only exception is `/propose-workflow`, which uses `ask_user_question` with `allowMultiple: true` to let the user validate which proposed workflows should be created before taking action
- **File-based input** — all context comes from files, not from asking the user
- **Git Flow enforced** — every workflow runs `git-flow-check.sh` before starting and creates a branch via `git-flow-branch.sh` (see Git Flow Convention above)
- **Metacognition** — every workflow runs `/verify-output` before committing, to self-evaluate the coherence of its output. If verification fails (CRITICAL issues), the workflow must fix them before committing — no unverified code is committed
- **Traceable output** — every workflow execution writes a trace to `/docs`
- **Timestamped** — every output file and trace includes a timestamp (see Timestamp Convention above)
- **Improvable** — because traces are files, you can review past executions and improve the workflow
- **Idempotent** — running the same workflow with the same input should produce the same result
