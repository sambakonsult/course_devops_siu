# Workflow Proposal Trace

**Timestamp:** 2026-07-13T08:04:00Z

## Source

Analyzed the current chat conversation (no export file provided — analyzed live session).

## Patterns Identified

| # | Pattern | Occurrences | Recurring? | Multi-step? | Context-heavy? |
|---|---|---|---|---|---|
| 1 | Creating Dockerfiles for new services | 4 (backend, frontend, backoffice, nginx) | Yes | Yes (Dockerfile + config + compose) | Yes (base image, ports, deps, conventions) |
| 2 | Adding services to docker-compose.yml | 6 (all services) | Yes | Yes (service block + network + volume + depends_on) | Yes (existing pattern to follow) |
| 3 | Creating workflow files | 9 files | Yes | Yes (frontmatter + 4 sections) | Yes (convention structure) |
| 4 | Bulk updating workflows when convention changes | 2 times (decisional restructure + timestamps) | Yes | Yes (read all + update all + verify) | Yes (convention to apply) |
| 5 | Writing collapsible answers in Learning.md | 10 sections | Yes | No (single edit per section) | No (content is unique each time) |
| 6 | Reading files in parallel before editing | Systematic | Yes | No (built into Cascade) | No (already in convention) |

## Existing Workflows (Already Covered)

| Workflow | Covers |
|---|---|
| `/plan-feature` | Planning a feature before coding |
| `/build-feature` | Building a feature incrementally |
| `/review-generated-code` | Reviewing AI-generated code |
| `/debug-issue` | Debugging systematically |
| `/fix-bug-with-context` | Fixing a bug with minimal changes |
| `/git-commit` | Making conventional commits |
| `/add-test` | Adding tests for a feature |
| `/refactor-code` | Refactoring code |
| `/propose-workflow` | Proposing new workflows from chat analysis |

## Proposed Workflows

### 1. `/add-docker-service` (ACCEPTED)

**Rationale:** Patterns 1 and 2 are the same action — adding a Docker service requires creating a Dockerfile, optional config files, and updating docker-compose.yml. This was done 4+ times in this session and follows a strict convention each time. No existing workflow covers Docker infrastructure changes.

**File created:** `.windsurf/workflows/add-docker-service.md`

**Input:** `docs/feature-requests/<name>.md` — service description
**Output:** `docs/docker-services/<timestamp>-<service-name>.md` — trace of files created and compose changes

**New docs directory:** `docs/docker-services/`

### 2. `/update-workflows` (ACCEPTED)

**Rationale:** Pattern 4 occurred twice in this session — first to restructure all workflows into a decisional format, then to add timestamps to all outputs. Each time, the same convention change was applied to all 9 workflow files manually. This is a clear recurring pattern with heavy context (must read all files, apply change consistently, verify). The existing `/propose-workflow` only creates new workflows — it does not update existing ones.

**File created:** `.windsurf/workflows/update-workflows.md`

**Input:** `docs/workflow-convention-updates/<name>.md` — convention change description
**Output:** `docs/workflow-proposals/<timestamp>-convention-update.md` — trace of files updated

**New docs directory:** `docs/workflow-convention-updates/`

## Rejected Proposals

| Pattern | Reason for rejection |
|---|---|
| Writing collapsible answers in Learning.md | Content is unique each time — no reusable pattern beyond the `<details>` wrapper, which is a formatting detail, not a workflow |
| Reading files in parallel before editing | Already built into Cascade's behavior and documented in the workflow convention's Context section |
| Creating quiz/documentation content | Too varied — each documentation task has different structure, audience, and content. Not suitable for a decisional workflow |

## Files Created

- `.windsurf/workflows/add-docker-service.md` — workflow for adding Docker services
- `.windsurf/workflows/update-workflows.md` — workflow for bulk-updating workflows on convention changes
- `docs/docker-services/` — new output directory for `/add-docker-service`
- `docs/workflow-convention-updates/` — new input directory for `/update-workflows`
- `docs/workflow-proposals/2026-07-13T08-04-00-convention-update.md` — this trace file

## Updated Directory Structure

```
docs/
├── WORKFLOW-CONVENTION.md
├── feature-requests/
├── plans/
├── features/
├── errors/
├── reviews/
├── refactors/
├── tests/
├── commits/
├── chat-exports/
├── workflow-proposals/
├── docker-services/              # NEW — output of /add-docker-service
└── workflow-convention-updates/  # NEW — input for /update-workflows
```
