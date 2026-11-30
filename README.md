# agent-project-memory

Shared rules, hooks and standards for agent-driven projects. One place to change; every repo picks it up.

## Layout

- `global/`: rules and hooks for every repo on a machine. Install with `make install-global`.
- `scripts/install-global.py`: the installer behind that target (merges, never overwrites).
  - `CLAUDE.md`: uv-only Python, Makefile standard pointer, commit-after-turn rule.
  - `settings.json`: Stop hook (commit after each turn) and PreToolUse hook (blocks `pip install`).
  - `hooks/commit-after-turn.sh`, `hooks/block-pip.sh`.
- `Makefile`: `make help` lists the targets; `make check` runs the tests.
- `steps/`: procedures agents follow. `create-project-from-boilerplate.md` is the step for starting a new repo.
- `shared-standard/makefile-standard/`: the Makefile standard (`SKILL.md`), a reference Makefile, a change-detection script and checkmake config.

## Install the global layer (per machine)

```sh
make install-global     # installs into ~/.claude (override: make install-global CLAUDE_HOME=...)
make check-global       # exits non-zero if the install is missing or out of date
```

`install-global` copies the hooks, adds one managed block to `CLAUDE.md` (your own text is kept), and adds its hook entries to `settings.json` alongside whatever is already there. Each changed file is backed up first as `<file>.bak-agent-project-memory-<timestamp>`. Running it twice changes nothing.

Hooks in `~/.claude/settings.json` apply to every session, so a new repo needs no setup.

## Safety defaults

- The commit hook commits locally only. It never pushes, never commits on `main`/`master`, and never stages `.env*`, `*.tokens` or files named `*secret*`.
- The pip hook is a hard stop (exit 2). Use `uv` instead.
