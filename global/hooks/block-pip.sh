#!/usr/bin/env bash
# PreToolUse hook (Bash): block pip installs. Exit 2 blocks the call and shows the message.
input=$(cat)
cmd=$(printf '%s' "$input" | python3 -c 'import json,sys
try:
    print(json.load(sys.stdin).get("tool_input",{}).get("command",""))
except Exception:
    print("")')

if printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])(pip3?|python3? -m pip|uv pip)[[:space:]]+install|python3? -m pip[[:space:]]+install|pip3?[[:space:]]+install'; then
  echo "Blocked: use uv instead of pip. Examples: uv add <pkg>, uv sync --frozen, uv run <cmd>." >&2
  exit 2
fi
exit 0
