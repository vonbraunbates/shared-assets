GH ?= gh
JQ ?= jq
SKOPEO ?= skopeo
AWK ?= awk
JQ_DIR := scripts/jq
AWK_DIR := scripts/awk

WORKFLOW ?= mega-linter.yml
BRANCH   ?= ml
JOB_NAME ?= MegaLinter

RUN_ID ?=
JOB_ID ?=
IMAGE ?=

.PHONY: image-ref image-size run-id job-id job-log benchmark-run benchmark-pull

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
		-f "$(JQ_DIR)/image-size.jq"

run-id:
	@set -eu; \
	id="$(RUN_ID)"; \
	if [ -z "$$id" ]; then \
		data=$$($(GH) run list \
			--workflow "$(WORKFLOW)" \
			--branch "$(BRANCH)" \
			--limit 1 \
			--json databaseId); \
		id=$$(printf '%s\n' "$$data" | $(JQ) -r -f "$(JQ_DIR)/run-id.jq"); \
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
			--json jobs); \
		id=$$(printf '%s\n' "$$data" | $(JQ) -r --arg name "$(JOB_NAME)" -f "$(JQ_DIR)/job-id.jq"); \
	fi; \
	test -n "$$id" || \
		{ echo "ERROR: No matching job found." >&2; exit 1; }; \
	printf '%s\n' "$$id"

job-log:
	@set -eu; \
	run_id=$$($(MAKE) --no-print-directory run-id); \
	job_id=$$($(MAKE) --no-print-directory job-id RUN_ID="$$run_id"); \
	$(GH) run view "$$run_id" --job "$$job_id" --log

benchmark-run:
	@set -eu; \
	run_id=$$($(MAKE) --no-print-directory run-id); \
	job_id=$$($(MAKE) --no-print-directory job-id RUN_ID="$$run_id"); \
	data=$$($(GH) run view "$$run_id" --json jobs); \
	printf '\n## Benchmark summary\n\n'; \
	printf 'Run ID\t%s\n' "$$run_id"; \
	printf 'Job ID\t%s\n' "$$job_id"; \
	printf '%s\n' "$$data" | $(JQ) -r \
		--argjson id "$$job_id" \
		-f "$(JQ_DIR)/benchmark-summary.jq"; \
	printf '\n## Step timings\n\n'; \
	printf 'Step\tSeconds\tConclusion\n'; \
	printf '%s\n' "$$data" | $(JQ) -r \
		--argjson id "$$job_id" \
		-f "$(JQ_DIR)/benchmark-steps.jq" ; \
	printf '\n## Container image\n\n'; \
	$(MAKE) --no-print-directory image-size \
		RUN_ID="$$run_id" JOB_ID="$$job_id"; \
	printf '\n## Container pull performance\n\n'; \
	$(MAKE) --no-print-directory benchmark-pull RUN_ID="$$run_id" JOB_ID="$$job_id"

benchmark-pull:
	@set -eu; \
	log=$$($(MAKE) --no-print-directory job-log); \
	events=$$(printf '%s\n' "$$log" | $(AWK) -f "$(AWK_DIR)/pull-events.awk"); \
	printf '%s\n' "$$events" | $(JQ) -Rrs -f "$(JQ_DIR)/benchmark-pull.jq"
