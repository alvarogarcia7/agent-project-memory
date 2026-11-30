SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help
.PHONY: help install-global check-global check hooks-test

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

check: ## Syntax-check scripts and JSON, then run the hook tests
	bash -n global/hooks/*.sh scripts/*.sh shared-standard/makefile-standard/scripts/*.sh
	$(PY) -m py_compile scripts/install-global.py
	$(PY) -m json.tool global/settings.json >/dev/null
	$(MAKE) hooks-test
