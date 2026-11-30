# Global rules (every repo)

## Python: uv only

- Install and run with uv: `uv sync --frozen`, `uv run <cmd>`, `uv add <pkg>`.
- Never run `pip install`, `python -m pip` or edit `requirements*.txt` by hand.
- The PreToolUse hook blocks pip; if it blocks you, switch to uv rather than working around it.

## Makefiles

- Follow the standard in `makefile-standard` (`shared-standard/makefile-standard/SKILL.md` in agent-project-memory).
- Start from its reference Makefile. Every target has a `## description` for `make help`.
- Targets that check code run only on changed files (`scripts/changed-targets.sh`).

## Commits

- A Stop hook commits your changes after each turn, locally, on the current branch. It never pushes.
- Keep commit messages meaningful before a merge request: squash the auto-commits when you prepare the MR.
- Never commit secrets. Tokens live in `~/.tokens`; never print or copy them.

## New projects

- Start new repos from the boilerplate step in `steps/create-project-from-boilerplate.md`.
