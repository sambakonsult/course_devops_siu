#!/usr/bin/env bash
#
# git-flow-branch.sh — Create a Git Flow branch for a Windsurf workflow
#
# Called after git-flow-check.sh passes. Creates the appropriate branch
# type based on the workflow's purpose, from the correct base branch.
#
# Usage: bash scripts/git-flow-branch.sh <type> <name>
#
# Arguments:
#   type — branch type: feature, bugfix, hotfix, refactor, test, docs
#   name — short descriptive name (kebab-case, no spaces)
#
# Exit codes:
#   0 — branch created and checked out
#   1 — error (message printed to stderr)
#
# Output (stdout): the full branch name (e.g., "feature/user-auth")
#

set -euo pipefail

TYPE="${1:-}"
NAME="${2:-}"

if [ -z "$TYPE" ] || [ -z "$NAME" ]; then
  echo "ERROR: Usage: bash scripts/git-flow-branch.sh <type> <name>" >&2
  echo "  type: feature, bugfix, hotfix, refactor, test, docs" >&2
  echo "  name: short kebab-case description (e.g., user-auth, db-timeout)" >&2
  exit 1
fi

# --- Validate type ---
case "$TYPE" in
  feature|bugfix|hotfix|refactor|test|docs)
    ;;
  *)
    echo "ERROR: Invalid branch type '$TYPE'." >&2
    echo "  Valid types: feature, bugfix, hotfix, refactor, test, docs" >&2
    exit 1
    ;;
esac

# --- Validate name (kebab-case, no spaces, no slashes) ---
if echo "$NAME" | grep -qE '[[:space:]]|/'; then
  echo "ERROR: Branch name must not contain spaces or slashes." >&2
  echo "  Use kebab-case: e.g., 'user-auth', 'db-connection-timeout'" >&2
  exit 1
fi

BRANCH_NAME="${TYPE}/${NAME}"

# --- Determine base branch ---
# Hotfixes branch from main, everything else from develop.
case "$TYPE" in
  hotfix)
    BASE_BRANCH="main"
    ;;
  *)
    BASE_BRANCH="develop"
    ;;
esac

# --- Verify base branch exists ---
if ! git show-ref --verify --quiet "refs/heads/${BASE_BRANCH}" 2>/dev/null; then
  echo "ERROR: Base branch '${BASE_BRANCH}' does not exist." >&2
  exit 1
fi

# --- Verify branch does not already exist ---
if git show-ref --verify --quiet "refs/heads/${BRANCH_NAME}" 2>/dev/null; then
  echo "ERROR: Branch '${BRANCH_NAME}' already exists." >&2
  echo "  → Delete it first: git branch -D ${BRANCH_NAME}" >&2
  echo "  → Or continue work: git checkout ${BRANCH_NAME}" >&2
  exit 1
fi

# --- Create and switch to the branch ---
git checkout "$BASE_BRANCH"
git checkout -b "$BRANCH_NAME"

echo "$BRANCH_NAME"
exit 0
