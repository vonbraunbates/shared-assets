# This directory
CSPELL_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

# Directory of the common makefile
include $(CSPELL_DIR)../../common/Makefile

LOG_FILE ?=
CSPELL_DICTIONARY ?=
OUTPUT_DIR ?= /tmp/outputs
CSPELL_CANDIDATES ?= $(OUTPUT_DIR)/cspell-candidates.txt

.PHONY: help cspell-extract cspell-words cspell-review
.DEFAULT_GOAL := help

help:
	@printf '\nCSpell maintenance utilities\n\n'
	@printf '%-24s %s\n' \
		"cspell-extract" "Extract unique unknown words" \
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

# Extract mispellings from the linter log
cspell-extract:
	@set -eu; \
	if [ -n "$(LOG_FILE)" ]; then \
		log=$$(cat "$(LOG_FILE)"); \
	else \
		log=$$($(MAKE) --no-print-directory job-log); \
	fi; \
	printf '%s\n' "$$log" | \
		$(AWK) -f "$(CSPELL_DIR)scripts/awk/cspell-words.awk" | \
		LC_ALL=C sort -u

# Print the output of cspell-extract to file for review.
# keep cspell-words as a phony target that explicitly regenerates the file, rather than an ordinary timestamp-based Make target. 
# GitHub workflow logs are remote inputs, so Make cannot reliably determine whether an existing candidate file is up to date.
cspell-words:
	@set -eu; \
	mkdir -p "$(dir $(CSPELL_CANDIDATES))"; \
	$(MAKE) --no-print-directory cspell-extract \
		> "$(CSPELL_CANDIDATES).tmp"; \
	mv "$(CSPELL_CANDIDATES).tmp" "$(CSPELL_CANDIDATES)"; \
	printf 'Candidates: %s\n' "$(CSPELL_CANDIDATES)"; \
	printf 'Unique words: '; \
	wc -l < "$(CSPELL_CANDIDATES)"

# Do not make cspell-words a prerequisite of cspell-review!
# Otherwise, Make could regenerate the candidate file and overwrite any manual edits made during review.
cspell-review:
	@set -eu; \
	test -n "$(CSPELL_DICTIONARY)" || \
		{ echo "ERROR: Specify CSPELL_DICTIONARY." >&2; exit 1; }; \
	test -r "$(CSPELL_CANDIDATES)" || \
		{ echo "ERROR: Run make cspell-words first." >&2; exit 1; }; \
	bash "$(LINTING_DIR)scripts/bash/cspell-review.sh" \
		"$(CSPELL_DICTIONARY)" < "$(CSPELL_CANDIDATES)"
