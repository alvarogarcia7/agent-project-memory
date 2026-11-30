#!/usr/bin/env bash
# Tests for global/hooks in a throwaway git repo. Exit non-zero on any failure.
set -eu
REPO=$(cd "$(dirname "$0")/.." && pwd)
HOOKS="$REPO/global/hooks"
fail=0
ok()  { echo "ok   - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cd "$T"
git init -q -b main
git -c user.name=t -c user.email=t@t commit -q --allow-empty -m init

# pip block
if echo '{"tool_input":{"command":"pip install requests"}}' | "$HOOKS/block-pip.sh" 2>/dev/null; then bad "pip install not blocked"; else ok "pip install blocked"; fi
if echo '{"tool_input":{"command":"uv add requests"}}' | "$HOOKS/block-pip.sh" 2>/dev/null; then ok "uv add allowed"; else bad "uv add wrongly blocked"; fi

# commit hook: main is skipped
echo y > m.txt
CLAUDE_PROJECT_DIR=$T "$HOOKS/commit-after-turn.sh"
[ "$(git rev-list --count HEAD)" = 1 ] && ok "no commit on main" || bad "committed on main"
git checkout -q -b feat
git add m.txt && git -c user.name=t -c user.email=t@t commit -q -m base
git checkout -q -b work

# commit hook: commits changes, excludes secrets
echo x > app.py; echo SECRET=1 > .env; echo tok > my.tokens; echo k > api_secret.txt
CLAUDE_PROJECT_DIR=$T "$HOOKS/commit-after-turn.sh"
files=$(git show --name-only --format= HEAD | sort | tr '\n' ' ')
case "$files" in *app.py*) ok "change committed";; *) bad "change not committed: $files";; esac
case "$files" in *.env*|*tokens*|*secret*) bad "secret-like file committed: $files";; *) ok "secret-like files excluded";; esac
git ls-files --error-unmatch .env >/dev/null 2>&1 && bad ".env tracked" || ok ".env untracked"

# commit hook: clean tree does nothing
before=$(git rev-parse HEAD)
CLAUDE_PROJECT_DIR=$T "$HOOKS/commit-after-turn.sh"
[ "$(git rev-parse HEAD)" = "$before" ] && ok "clean tree: no commit" || bad "clean tree committed"

# never pushes: no remote configured, so this is implied; check the script has no push
grep -q 'git push' "$HOOKS/commit-after-turn.sh" && bad "commit hook mentions git push" || ok "commit hook never pushes"

exit $fail
