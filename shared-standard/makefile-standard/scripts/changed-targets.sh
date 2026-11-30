#!/usr/bin/env bash
# Print files changed relative to BASE (default origin/main), plus uncommitted changes.
# Prints "FULL" and exits 0 if BASE cannot be resolved, so checks run everywhere rather than nowhere.
set -eu
base="${1:-origin/main}"

if ! git rev-parse --verify -q "$base^{commit}" >/dev/null; then
  echo "FULL"
  exit 0
fi

{
  git diff --name-only --diff-filter=ACMRT "$base"...HEAD 2>/dev/null || true
  git diff --name-only --diff-filter=ACMRT HEAD 2>/dev/null || true
  git ls-files --others --exclude-standard 2>/dev/null || true
} | sort -u | sed '/^$/d'
