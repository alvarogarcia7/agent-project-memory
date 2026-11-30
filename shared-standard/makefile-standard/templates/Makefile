# Standard Makefile. NOT copied into projects: run it with bin/std from a project folder.
#   std lint      (from the project folder; make -C points at the project)
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

STANDARD := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)

# Default base for "changed" detection. In GitLab MR pipelines, use the MR's diff base.
BASE ?= $(if $(CI_MERGE_REQUEST_DIFF_BASE_SHA),$(CI_MERGE_REQUEST_DIFF_BASE_SHA),origin/main)
FULL ?=

CHANGED := $(if $(FULL),FULL,$(shell $(STANDARD)/scripts/changed-targets.sh "$(BASE)" 2>/dev/null))
CHANGED_PY := $(filter %.py,$(CHANGED))

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*## ' $(lastword $(MAKEFILE_LIST)) | awk 'BEGIN {FS = ":.*## "} {printf "%-12s %s\n", $$1, $$2}'
.PHONY: help

sync: ## Install locked dependencies with uv
	uv sync --frozen
.PHONY: sync

lint: sync ## Lint changed Python files (all files with FULL=1)
	@if [ "$(CHANGED)" = "FULL" ]; then uv run ruff check .; \
	elif [ -z "$(CHANGED_PY)" ]; then echo "lint: no changes"; \
	else uv run ruff check $(CHANGED_PY); fi
.PHONY: lint

test: sync ## Run tests for changed Python files (all with FULL=1)
	@if [ "$(CHANGED)" = "FULL" ]; then uv run pytest; \
	elif [ -z "$(CHANGED_PY)" ]; then echo "test: no changes"; \
	else uv run pytest $(CHANGED_PY); fi
.PHONY: test

check: lint test ## Everything a merge request needs
.PHONY: check

all: check ## Default build: same as check
.PHONY: all

clean: ## Remove local caches (no effect on tracked files)
	rm -rf .pytest_cache .ruff_cache
.PHONY: clean
