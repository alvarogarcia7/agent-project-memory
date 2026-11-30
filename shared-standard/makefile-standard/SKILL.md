---
name: makefile-standard
description: The Makefile standard for every project - uv for Python, changed-files-only checks, a self-documenting help target, and checkmake. Use when creating or editing a Makefile, or when a project's targets need to run only on changes.
---

# Makefile standard

## Rules

1. **Projects get no Makefile.** The standard lives in `templates/Makefile` and runs from outside the project: `bin/std <target>` from the project folder (or `PROJECT=/path bin/std <target>`). Do not copy it into a repo.
2. **Every target has a `## description`.** `make help` must list all targets.
3. **Phony targets: one `.PHONY` line per target, placed directly below that target's rule.** Never a combined `.PHONY: a b c` line at the top. `scripts/check-phony.py` enforces this.
4. **Python only through uv:** `uv sync --frozen`, `uv run`. Never `pip`.
5. **Changed files only.** Checks run on `CHANGED`, computed by `scripts/changed-targets.sh`:
   - Locally: diff against `BASE` (default `origin/main`) plus uncommitted changes.
   - In GitLab merge request pipelines: `CI_MERGE_REQUEST_DIFF_BASE_SHA`.
   - A check with no changed inputs prints `no changes` and exits 0.
6. **Strict shell:** `SHELL := /bin/bash`, `.SHELLFLAGS := -eu -o pipefail -c`.
7. **Deterministic:** no network calls inside lint or test targets; no timestamps or random names in outputs.
8. **Lint the Makefile** with `checkmake` (config in `checkmake.ini`) before committing.

## Override points

- `BASE=<ref>` to compare against another branch: `make lint BASE=origin/develop`.
- `FULL=1` to ignore changes and run everything (use before a release).

## Verify a Makefile

```sh
checkmake Makefile
make help
make -n lint      # dry run shows the commands
```
