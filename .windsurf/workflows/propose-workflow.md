---
description: Propose new workflows based on recurring patterns detected in recent chat exchanges
---

## Input
- `docs/chat-exports/<name>.md` — exported chat conversation to analyze for recurring actions

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions and structure to follow
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- All existing workflows in `.windsurf/workflows/` — to avoid duplicating existing workflows
- `docker-compose.yml` — to understand the project scope and services

## Process
1. Read the input chat export file
2. Read all existing workflow files in `.windsurf/workflows/` to know what is already covered
3. Analyze the chat conversation to identify recurring patterns:
   - Actions performed 3+ times (e.g., creating endpoints, adding Docker services, writing tests)
   - Repeated context provided manually in prompts (e.g., project structure, conventions, constraints)
   - Multi-step instructions that follow the same sequence each time
4. For each identified pattern:
   a. Check if an existing workflow already covers it — if yes, skip
   b. Determine if the pattern is worth a workflow (recurring, multi-step, context-heavy)
   c. Draft a workflow following the convention structure (Input, Context, Process, Output)
   d. Ensure the workflow is decisional (no user interaction)
   e. Ensure the workflow uses file-based input and writes trace to `/docs`
   f. **ISO 9001 process approach** — ensure the proposed workflow has clear inputs, outputs, and quality criteria
   g. **ISO 9001 continuous improvement** — document why this workflow improves the current process
5. Present all proposed workflows to the user using `ask_user_question` with `allowMultiple: true`:
   - Each proposed workflow is an option with a label (workflow name) and description (rationale)
   - The user selects which workflows to validate for creation
   - Include a brief summary of rejected proposals in the question context
6. For each workflow validated by the user:
   a. Write the workflow file to `.windsurf/workflows/<name>.md`
   b. Add the corresponding output directory to the docs structure if needed
7. Write the proposal trace to `docs/workflow-proposals/<timestamp>-<name>.md` containing:
   - **Patterns identified** — list of recurring actions found in the chat
   - **Existing workflows** — which patterns are already covered
   - **Proposed workflows** — name, description, and rationale for each new workflow
   - **Validated workflows** — which workflows the user approved for creation
   - **Rejected proposals** — patterns considered but not worth a workflow, with reason
   - **Files created** — list of workflow files written (only for validated workflows)

## Output
- `docs/workflow-proposals/<timestamp>-<name>.md` — analysis of chat, patterns found, workflows proposed, user validation result, files created
- New `.windsurf/workflows/<name>.md` files for each user-validated proposal

## Note
This is the only workflow that is **interactive** — it uses `ask_user_question` to let the user validate which proposed workflows should be created before taking action. All other workflows remain decisional and non-interactive.
