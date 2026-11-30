#!/usr/bin/env bash
# Stop hook: commit the working tree locally after each turn. Never pushes.
# Skips: not a git repo, no changes, detached HEAD, main/master.
set -u

cd "${CLAUDE_PROJECT_DIR:-$PWD}" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

branch=$(git symbolic-ref --short -q HEAD) || exit 0
case "$branch" in
  main|master) exit 0 ;;
esac

# Nothing to do if the tree is clean.
[ -n "$(git status --porcelain)" ] || exit 0

# Stage everything except secret-looking files.
git add -A -- . ':!.env' ':!.env.*' ':!*.tokens' ':!*secret*' ':!*.pem' ':!*.key' 2>/dev/null || exit 0

# Nothing staged after exclusions?
git diff --cached --quiet && exit 0

git commit -q -m "wip: auto-commit after turn ($(date -u +%Y-%m-%dT%H:%MZ))" \
  -m "Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>" >/dev/null 2>&1 || exit 0
exit 0
