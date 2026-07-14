---
description: Make a meaningful Git commit — conventional commits, scoped, descriptive
---

## Input
- No file input required — reads from git working tree state
- Optionally: `docs/features/<feature-name>/build-trace.md` or `docs/errors/<name>-fix.md` to use as commit context

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- Git working tree (`git status`, `git diff`)
- Current branch name — to determine merge target from the branch type (feature/*, bugfix/*, hotfix/*, refactor/*, test/*, docs/*)

## Process
1. Run `git status` to see all staged and unstaged changes
2. Run `git diff` (and `git diff --staged` if applicable) to review the actual changes
3. Read any provided trace file for additional context on what was done
4. Categorize the changes (ISO/IEC 12207 configuration management):
   - feat: a new feature
   - fix: a bug fix
   - refactor: code change that neither fixes a bug nor adds a feature
   - docs: documentation only changes
   - test: adding or correcting tests
   - chore: build, config, or tooling changes
   - security: security-related fix or improvement (ISO 27001)
5. If changes span multiple unrelated topics, split into multiple commits automatically:
   - Group files by topic/scope
   - Generate one commit message per group
   - Stage and commit each group separately
6. Generate commit message(s) following the conventional commits format:
   `<type>(<scope>): <description>`
   - type: one of the categories above
   - scope: the service or module affected (e.g., backend, frontend, nginx, docker)
   - description: imperative mood, lowercase, no period, max 72 chars
7. Stage the relevant files and commit with the generated message(s) on the current workflow branch
8. Determine the merge target from the current branch name:
   - `hotfix/*` → merge to `main` then `develop`
   - `feature/*`, `bugfix/*`, `refactor/*`, `test/*`, `docs/*` → merge to `develop`
9. Switch to the merge target branch and merge with `--no-ff`:
   - `git checkout develop && git merge --no-ff <current-branch>`
   - For hotfixes: also `git checkout main && git merge --no-ff <current-branch>`
10. Delete the workflow branch: `git branch -d <current-branch>`
11. Write the commit trace to `docs/commits/<timestamp>-<scope>.md`
12. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
13. Log the timestamp inline for each commit and merge operation

## Output
- `docs/commits/<timestamp>-<scope>.md` — commit hash, message, files staged, categorization reasoning, with timestamp
