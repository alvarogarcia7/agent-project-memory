SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help
.PHONY: help all sync lint test check clean

# Default base for "changed" detection. In GitLab MR pipelines, use the MR's diff base.
BASE ?= $(if $(CI_MERGE_REQUEST_DIFF_BASE_SHA),$(CI_MERGE_REQUEST_DIFF_BASE_SHA),origin/main)
FULL ?=

CHANGED := $(if $(FULL),FULL,$(shell scripts/changed-targets.sh "$(BASE)" 2>/dev/null))
CHANGED_PY := $(filter %.py,$(CHANGED))

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "%-12s %s\n", $$1, $$2}'

sync: ## Install locked dependencies with uv
	uv sync --frozen

lint: sync ## Lint changed Python files (all files with FULL=1)
	@if [ "$(CHANGED)" = "FULL" ]; then uv run ruff check .; \
	elif [ -z "$(CHANGED_PY)" ]; then echo "lint: no changes"; \
	else uv run ruff check $(CHANGED_PY); fi

test: sync ## Run tests for changed Python files (all with FULL=1)
	@if [ "$(CHANGED)" = "FULL" ]; then uv run pytest; \
	elif [ -z "$(CHANGED_PY)" ]; then echo "test: no changes"; \
	else uv run pytest $(CHANGED_PY); fi

check: lint test ## Everything a merge request needs

all: check ## Default build: same as check

clean: ## Remove local caches (no effect on tracked files)
	rm -rf .pytest_cache .ruff_cache
