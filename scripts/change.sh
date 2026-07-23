#!/usr/bin/env bash
# openspec-change — create an OpenSpec change on a new git feature branch
# Usage: npm run change -- <change-name>

set -euo pipefail

CHANGE_NAME="${1:-}"
if [ -z "$CHANGE_NAME" ]; then
  echo "Usage: npm run change -- <change-name>"
  echo "Example: npm run change -- add-focus-tree-path"
  exit 1
fi

# Ensure we're on develop
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "develop" ]; then
  echo "⚠ You are on '$CURRENT_BRANCH', not 'develop'."
  echo "  Switching to develop..."
  git checkout develop
  git pull origin develop 2>/dev/null || true
fi

# Create feature branch
BRANCH="feature/$CHANGE_NAME"
if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
  echo "⚠ Branch '$BRANCH' already exists. Checking out..."
  git checkout "$BRANCH"
else
  git checkout -b "$BRANCH"
  echo "✓ Created branch: $BRANCH"
fi

# Create the openspec change
echo ""
echo "Creating OpenSpec change: $CHANGE_NAME"
npx openspec new change "$CHANGE_NAME"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Ready!"
echo "  Branch:    $BRANCH"
echo "  Change:    openspec/changes/$CHANGE_NAME/"
echo ""
echo "  Next:"
echo "    1. Propose:  /opsx-propose $CHANGE_NAME"
echo "    2. Apply:    /opsx-apply"
echo "    3. Push:     git push -u origin $BRANCH"
echo "       (This auto-creates a PR to develop)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
