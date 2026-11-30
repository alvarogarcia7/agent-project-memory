SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help
.PHONY: help all install-global check-global check hooks-test test clean

CLAUDE_HOME ?= $(HOME)/.claude
PY ?= python3

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "%-16s %s\n", $$1, $$2}'

install-global: ## Install global rules and hooks into CLAUDE_HOME (merges, backs up first)
	$(PY) scripts/install-global.py --home "$(CLAUDE_HOME)"

check-global: ## Exit non-zero if CLAUDE_HOME is missing or out of date
	$(PY) scripts/install-global.py --home "$(CLAUDE_HOME)" --check

hooks-test: ## Run the hook tests in a throwaway git repo
	bash scripts/test-hooks.sh

all: check ## Default target: same as check

test: hooks-test ## Alias for hooks-test

clean: ## Remove local caches
	rm -rf scripts/__pycache__

check: ## Syntax-check scripts, JSON, Makefile lint, then the hook tests
	bash -n global/hooks/*.sh scripts/*.sh shared-standard/makefile-standard/scripts/*.sh
	$(PY) -m py_compile scripts/install-global.py
	$(PY) -m json.tool global/settings.json >/dev/null
	@command -v checkmake >/dev/null || { echo 'checkmake not found: see README'; exit 1; }
	checkmake --config=shared-standard/makefile-standard/checkmake.ini Makefile
	$(MAKE) hooks-test
