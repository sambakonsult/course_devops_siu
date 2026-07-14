#!/usr/bin/env bash
#
# git-flow-check.sh — Pre-flight check for Windsurf workflows
#
# Verifies that the repository is in a clean state before a workflow starts.
# Called at the beginning of every workflow that modifies code.
#
# Usage: bash scripts/git-flow-check.sh
#
# Exit codes:
#   0 — safe to proceed
#   1 — blocking issue found (message printed to stderr)
#

set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo "")"

if [ -z "$REPO_ROOT" ]; then
  echo "ERROR: Not inside a git repository." >&2
  exit 1
fi

CURRENT_BRANCH="$(git branch --show-current)"

# --- Check 1: Working tree must be clean ---
#
# No uncommitted changes allowed. The user must commit or stash before
# starting a new workflow. This prevents mixing unrelated changes.
#
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "ERROR: Working tree is dirty. Uncommitted changes detected on branch '$CURRENT_BRANCH'." >&2
  echo "  → Commit your changes: git add -A && git commit -m \"<message>\"" >&2
  echo "  → Or stash them:      git stash" >&2
  exit 1
fi

# --- Check 2: Must be on develop or main, not on a feature/bugfix/hotfix branch ---
#
# Workflows should not start from inside another workflow's branch.
# The current branch must be a base branch (develop or main).
#
case "$CURRENT_BRANCH" in
  feature/*|bugfix/*|hotfix/*|refactor/*|test/*|docs/*|release/*)
    echo "ERROR: Currently on branch '$CURRENT_BRANCH'." >&2
    echo "  → This is a workflow branch, not a base branch." >&2
    echo "  → Finish or abandon the current workflow first:" >&2
    echo "    git checkout develop  (or: git checkout main for hotfixes)" >&2
    exit 1
    ;;
esac

if [ "$CURRENT_BRANCH" != "develop" ] && [ "$CURRENT_BRANCH" != "main" ]; then
  echo "ERROR: Currently on branch '$CURRENT_BRANCH'." >&2
  echo "  → Workflows must start from 'develop' (or 'main' for hotfixes)." >&2
  echo "  → Switch: git checkout develop" >&2
  exit 1
fi

# --- Check 3: No unmerged feature/bugfix/hotfix branches ---
#
# If there are branches that have not been merged back to develop/main,
# a previous workflow may be incomplete. The user should merge or delete
# them before starting a new workflow.
#
UNMERGED_BRANCHES="$(git branch --no-merged develop 2>/dev/null | grep -E '^\s+(feature|bugfix|hotfix|refactor|test|docs)/' || true)"

if [ -n "$UNMERGED_BRANCHES" ]; then
  echo "ERROR: Unmerged workflow branches detected:" >&2
  echo "$UNMERGED_BRANCHES" | sed 's/^/    /' >&2
  echo "" >&2
  echo "  → A previous workflow may be incomplete." >&2
  echo "  → Merge it:  git checkout develop && git merge --no-ff <branch>" >&2
  echo "  → Or delete: git branch -D <branch>" >&2
  exit 1
fi

# --- Check 4: develop branch must exist ---
#
# If using Git Flow, the develop branch must exist. If it does not,
# the user needs to initialize Git Flow first.
#
if ! git show-ref --verify --quiet refs/heads/develop 2>/dev/null; then
  echo "ERROR: 'develop' branch does not exist." >&2
  echo "  → Initialize Git Flow: git checkout -b develop main" >&2
  exit 1
fi

# --- All checks passed ---
echo "OK: Repository is clean. Current branch: '$CURRENT_BRANCH'. Ready for workflow."
exit 0
