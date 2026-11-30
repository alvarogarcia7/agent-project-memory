# Step: create a project from the boilerplate

Use this whenever a new repo is started. Do not write the scaffolding by hand.

1. **Pick the boilerplate.** Default: the Python-with-uv template. Inspect https://github.com/alvarogarcia7?tab=repositories&q=boilerplate&type=&language=&sort= for more. Stop and ask if the project needs something else.
2. **Create the directory** and copy the boilerplate files. Do not copy a Makefile: the standard runs from outside the project with `shared-standard/makefile-standard/bin/std` (`std lint`, `std test`, `std check`).
3. **Set up Python** with uv only: `uv init --no-workspace` if there is no `pyproject.toml`, then `uv sync`. Commit `uv.lock`.
4. **Write `AGENTS.md`**: the project's purpose, its test and lint commands (as Makefile targets), and which path patterns map to which targets. Keep it short; link `global/CLAUDE.md` for the shared rules.
5. **Map changed paths to targets** in the standard's `CHANGED_*` variables (in `shared-standard/makefile-standard/templates/Makefile`). A target that has no changed inputs must print "no changes" and exit 0.
6. **Verify before the first commit:**
   - `std help` lists every target with a description.
   - `std lint` and `std test` pass on the empty project.
   - The project has no `Makefile` (`ls Makefile` finds nothing).
   - `grep -rn "pip install" .` finds nothing.
7. **Initialise git:** `git init -b main`, commit as `chore: create project from boilerplate` with the Co-Authored-By trailer, then create the remote repo and push.
8. **Report** the repo URL, the make targets, and anything you chose on the user's behalf.

Do not add CI or hooks beyond the boilerplate without asking.
