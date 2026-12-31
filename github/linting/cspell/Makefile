# This directory
CSPELL_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

# Directory of the common makefile
include $(CSPELL_DIR)../../common/Makefile

LOG_FILE ?=
CSPELL_DICTIONARY ?=

.PHONY: help cspell-words cspell-review
.DEFAULT_GOAL := help

help:
	@printf '\nCSpell maintenance utilities\n\n'
	@printf '%-24s %s\n' \
		"cspell-words" "Extract unique unknown words" \
		"cspell-review" "Interactively update a dictionary" \
		"debug-cspell" "Check configuration and script paths" \
		"debug" "Display common GitHub configuration" \
		"debug-run" "Resolve workflow and job identifiers" \
		"run-id" "Retrieve workflow run ID" \
		"job-id" "Retrieve job ID" \
		"job-log" "Retrieve complete job log"
	@printf '\nConfiguration variables\n\n'
	@printf '%-24s %s\n' \
		"REPO" "Target GitHub repository" \
		"WORKFLOW" "Workflow filename or ID" \
		"BRANCH" "Optional branch filter" \
		"RUN_ID" "Explicit workflow run ID" \
		"JOB_ID" "Explicit job ID" \
		"JOB_NAME" "Job name for discovery" \
		"LOG_FILE" "Local log file instead of GitHub" \
		"CSPELL_DICTIONARY" "Path to project dictionary"
	@printf '\nSee README.md for usage examples.\n'

debug-cspell: debug-common
	@printf '\n## CSpell configuration\n\n'
	@printf '%-22s %s\n' \
		"LINTING_DIR" "$(LINTING_DIR)" \
		"AWK" "$(AWK)" \
		"LOG_FILE" "$(LOG_FILE)" \
		"CSPELL_DICTIONARY" "$(CSPELL_DICTIONARY)"
	@printf '\n## Required scripts\n\n'
	@set -eu; \
	for file in \
		"$(LINTING_DIR)scripts/awk/cspell-words.awk" \
		"$(LINTING_DIR)scripts/bash/cspell-review.sh"; do \
		if [ -r "$$file" ]; then \
			printf 'OK: %s\n' "$$file"; \
		else \
			printf 'ERROR: Missing or unreadable: %s\n' "$$file" >&2; \
			exit 1; \
		fi; \
	done

cspell-words:
	@set -eu; \
	if [ -n "$(LOG_FILE)" ]; then \
		log=$$(cat "$(LOG_FILE)"); \
	else \
		log=$$($(MAKE) --no-print-directory job-log); \
	fi; \
	printf '%s\n' "$$log" | \
		$(AWK) -f "$(CSPELL_DIR)scripts/awk/cspell-words.awk" | \
		LC_ALL=C sort -u

cspell-review:
	@set -eu; \
	test -n "$(CSPELL_DICTIONARY)" || \
		{ echo "ERROR: Specify CSPELL_DICTIONARY." >&2; exit 1; }; \
	words=$$($(MAKE) --no-print-directory cspell-words); \
	printf '%s\n' "$$words" | \
		bash "$(CSPELL_DIR)scripts/bash/cspell-review.sh" \
		"$(CSPELL_DICTIONARY)"
