# agent-project-memory

Shared rules, hooks and standards for agent-driven projects. One place to change; every repo picks it up.

## Layout

- `global/`: rules and hooks for every repo on a machine. Install once (see below).
  - `CLAUDE.md`: uv-only Python, Makefile standard pointer, commit-after-turn rule.
  - `settings.json`: Stop hook (commit after each turn) and PreToolUse hook (blocks `pip install`).
  - `hooks/commit-after-turn.sh`, `hooks/block-pip.sh`.
- `steps/`: procedures agents follow. `create-project-from-boilerplate.md` is the step for starting a new repo.
- `shared-standard/makefile-standard/`: the Makefile standard (`SKILL.md`), a reference Makefile, a change-detection script and checkmake config.

## Install the global layer (per machine)

```sh
mkdir -p ~/.claude/hooks
cp global/hooks/*.sh ~/.claude/hooks/ && chmod +x ~/.claude/hooks/*.sh
cp global/CLAUDE.md ~/.claude/CLAUDE.md   # merge by hand if you already have one
# merge global/settings.json into ~/.claude/settings.json (keep your existing keys)
```

Hooks in `~/.claude/settings.json` apply to every session, so a new repo needs no setup.

## Safety defaults

- The commit hook commits locally only. It never pushes, never commits on `main`/`master`, and never stages `.env*`, `*.tokens` or files named `*secret*`.
- The pip hook is a hard stop (exit 2). Use `uv` instead.
