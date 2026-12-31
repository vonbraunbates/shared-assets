# Include the common recipes
BENCHMARK_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
include $(BENCHMARK_DIR)../common/Makefile

BENCHMARK_JQ_DIR := $(BENCHMARK_DIR)scripts/jq
BENCHMARK_AWK_DIR := $(BENCHMARK_DIR)scripts/awk

AWK ?= awk
SKOPEO ?= skopeo
IMAGE  ?=

.PHONY: image-ref image-size benchmark-run benchmark-pull
.DEFAULT_GOAL := benchmark-run

image-ref:
	@set -eu; \
	image="$(IMAGE)"; \
	if [ -z "$$image" ]; then \
		log=$$($(MAKE) --no-print-directory job-log); \
		image=$$(printf '%s\n' "$$log" | \
			sed -nE 's|.*##\[command\].*docker pull ([^[:space:]]+).*|\1|p' | \
			grep -i megalinter | sort -u); \
	fi; \
	test -n "$$image" || \
		{ echo "ERROR: No MegaLinter image found." >&2; exit 1; }; \
	test "$$(printf '%s\n' "$$image" | wc -l | tr -d ' ')" -eq 1 || \
		{ echo "ERROR: Multiple MegaLinter images found." >&2; exit 1; }; \
	printf '%s\n' "$$image"

image-size:
	@set -eu; \
	image=$$($(MAKE) --no-print-directory image-ref); \
	manifest=$$($(SKOPEO) inspect --raw "docker://$$image"); \
	printf 'Image\t%s\n' "$$image"; \
	printf '%s\n' "$$manifest" | $(JQ) -er \
		-f "$(BENCHMARK_JQ_DIR)/image-size.jq"

benchmark-run:
	@set -eu; \
	run_id=$$($(MAKE) --no-print-directory run-id); \
	job_id=$$($(MAKE) --no-print-directory job-id RUN_ID="$$run_id"); \
	data=$$($(GH) run view "$$run_id" $(GH_REPO_ARG) --json jobs); \
	printf '\n## Benchmark summary\n\n'; \
	printf 'Run ID\t%s\n' "$$run_id"; \
	printf 'Job ID\t%s\n' "$$job_id"; \
	printf '%s\n' "$$data" | $(JQ) -r \
		--argjson id "$$job_id" \
		-f "$(BENCHMARK_JQ_DIR)/benchmark-summary.jq"; \
	printf '\n## Step timings\n\n'; \
	printf 'Step\tSeconds\tConclusion\n'; \
	printf '%s\n' "$$data" | $(JQ) -r \
		--argjson id "$$job_id" \
		-f "$(BENCHMARK_JQ_DIR)/benchmark-steps.jq" ; \
	printf '\n## Container image\n\n'; \
	$(MAKE) --no-print-directory image-size \
		RUN_ID="$$run_id" JOB_ID="$$job_id"; \
	printf '\n## Container pull performance\n\n'; \
	$(MAKE) --no-print-directory benchmark-pull RUN_ID="$$run_id" JOB_ID="$$job_id"

benchmark-pull:
	@set -eu; \
	log=$$($(MAKE) --no-print-directory job-log); \
	events=$$(printf '%s\n' "$$log" | $(AWK) -f "$(BENCHMARK_AWK_DIR)/pull-events.awk"); \
	printf '%s\n' "$$events" | $(JQ) -Rrs -f "$(BENCHMARK_JQ_DIR)/benchmark-pull.jq"

.PHONY: debug-benchmark

debug-benchmark: debug
	@printf '\n## Benchmarking configuration\n\n'
	@printf '%-24s %s\n' \
		"BENCHMARK_DIR" "$(BENCHMARK_DIR)" \
		"BENCHMARK_JQ_DIR" "$(BENCHMARK_JQ_DIR)" \
		"BENCHMARK_AWK_DIR" "$(BENCHMARK_AWK_DIR)" \
		"AWK" "$(AWK)" \
		"SKOPEO" "$(SKOPEO)" \
		"IMAGE" "$(IMAGE)"
	@printf '\n## Required files\n\n'
	@set -eu; \
	for file in \
		"$(BENCHMARK_DIR)../common/Makefile" \
		"$(BENCHMARK_JQ_DIR)/image-size.jq" \
		"$(BENCHMARK_JQ_DIR)/benchmark-summary.jq" \
		"$(BENCHMARK_JQ_DIR)/benchmark-steps.jq" \
		"$(BENCHMARK_JQ_DIR)/benchmark-pull.jq" \
		"$(BENCHMARK_AWK_DIR)/pull-events.awk"; do \
		if [ -f "$$file" ] && [ -r "$$file" ]; then \
			printf 'OK: %s\n' "$$file"; \
		else \
			printf 'ERROR: Missing or unreadable: %s\n' "$$file" >&2; \
			exit 1; \
		fi; \
	done
