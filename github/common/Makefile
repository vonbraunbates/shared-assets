# Shared GitHub Actions workflow retrieval recipes.

# Shell utilities need to be installed and on $PATH
AWK ?= awk
GH ?= gh
JQ ?= jq

# Details of the target repository on which to run bechmarking
WORKFLOW ?= mega-linter.yml
JOB_NAME ?= MegaLinter
REPO   ?=
BRANCH ?=
RUN_ID ?=
JOB_ID ?=

GH_REPO_ARG = $(if $(strip $(REPO)),--repo "$(REPO)")
BRANCH_ARG  = $(if $(strip $(BRANCH)),--branch "$(BRANCH)")

WORKFLOW_RUNS_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

.PHONY: debug-common debug-run run-id job-id job-log
.DEFAULT_GOAL: debug-common

debug-common:
	@printf '\n## GitHub Actions configuration\n\n'
	@printf '%-22s %s\n' \
		"GH" "$(GH)" \
		"JQ" "$(JQ)" \
		"REPO" "$(REPO)" \
		"WORKFLOW" "$(WORKFLOW)" \
		"BRANCH" "$(BRANCH)" \
		"JOB_NAME" "$(JOB_NAME)" \
		"RUN_ID" "$(RUN_ID)" \
		"JOB_ID" "$(JOB_ID)"
	@printf '\n## Derived arguments\n\n'
	@printf '%-22s %s\n' \
		"GH_REPO_ARG" '$(GH_REPO_ARG)' \
		"BRANCH_ARG" '$(BRANCH_ARG)'
	@printf '\n## Paths\n\n'
	@printf '%-22s %s\n' \
		"CURDIR" "$(CURDIR)" \
		"WORKFLOW_RUNS_DIR" "$(WORKFLOW_RUNS_DIR)" \
		"MAKEFILE_LIST" "$(MAKEFILE_LIST)"
	@printf '\n## Variable origins\n\n'
	@printf '%-22s %s\n' \
		"REPO" "$(origin REPO)" \
		"BRANCH" "$(origin BRANCH)" \
		"WORKFLOW" "$(origin WORKFLOW)" \
		"JOB_NAME" "$(origin JOB_NAME)" \
		"RUN_ID" "$(origin RUN_ID)" \
		"JOB_ID" "$(origin JOB_ID)"

debug-run: debug
	@set -eu; \
	run_id=$$($(MAKE) --no-print-directory run-id); \
	job_id=$$($(MAKE) --no-print-directory job-id RUN_ID="$$run_id"); \
	printf '\n## Resolved workflow identifiers\n\n'; \
	printf '%-22s %s\n' \
		"Resolved RUN_ID" "$$run_id" \
		"Resolved JOB_ID" "$$job_id"

run-id:
	@set -eu; \
	id="$(RUN_ID)"; \
	if [ -z "$$id" ]; then \
		data=$$($(GH) run list $(GH_REPO_ARG) \
			--workflow "$(WORKFLOW)" \
			$(BRANCH_ARG) \
			--limit 1 \
			--json databaseId); \
		id=$$(printf '%s\n' "$$data" | \
			$(JQ) -r -f "$(WORKFLOW_RUNS_DIR)jq/run-id.jq"); \
	fi; \
	test -n "$$id" || \
		{ echo "ERROR: No run found." >&2; exit 1; }; \
	printf '%s\n' "$$id"

job-id:
	@set -eu; \
	id="$(JOB_ID)"; \
	if [ -z "$$id" ]; then \
		run_id=$$($(MAKE) --no-print-directory run-id); \
		data=$$($(GH) run view "$$run_id" \
			$(GH_REPO_ARG) --json jobs); \
		id=$$(printf '%s\n' "$$data" | \
			$(JQ) -r --arg name "$(JOB_NAME)" \
			-f "$(WORKFLOW_RUNS_DIR)jq/job-id.jq"); \
	fi; \
	test -n "$$id" || \
		{ echo "ERROR: No matching job found." >&2; exit 1; }; \
	printf '%s\n' "$$id"

job-log:
	@set -eu; \
	run_id=$$($(MAKE) --no-print-directory run-id); \
	job_id=$$($(MAKE) --no-print-directory job-id RUN_ID="$$run_id"); \
	$(GH) run view "$$run_id" $(GH_REPO_ARG) \
		--job "$$job_id" --log
