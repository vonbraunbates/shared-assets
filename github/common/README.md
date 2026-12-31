# Common GitHub Actions utilities

Reusable GNU Make recipes for retrieving GitHub Actions workflow runs, job identifiers and logs.

These utilities provide shared infrastructure for the benchmarking and linting tools, avoiding duplication of GitHub CLI commands.

## Prerequisites

- GNU Make
- GitHub CLI (`gh`)
- Jq (`jq`)
- Authenticated GitHub CLI session with access to the target repository

Check authentication using:

```bash
gh auth status
```

## Quick start

Include in the consuming Makefile:

```makefile
.DEFAULT_GOAL := help

include ../common/Makefile
```

Adjust the relative path as necessary.

Set `.DEFAULT_GOAL` to an appropriate target in the consuming Makefile to prevent an included recipe becoming the default target.

### Available recipes

| Recipe | Description |
|---|---|
| `make run-id` | Retrieve the latest matching workflow run ID. |
| `make job-id` | Retrieve the matching job ID. |
| `make job-log` | Retrieve the complete job log. |
| `make debug-common` | Display effective configuration and resolved paths without querying GitHub. |
| `make debug-run` | Display configuration and resolve workflow and job identifiers. |

### Configuration variables

All variables can be overridden when invoking Make.

| Variable | Default | Description |
|---|---|---|
| `GH` | `gh` | GitHub CLI executable. |
| `JQ` | `jq` | Jq executable. |
| `REPO` | Current repository | Target repository in `OWNER/REPO` format. |
| `WORKFLOW` | `mega-linter.yml` | Workflow filename or identifier. |
| `BRANCH` | Unspecified | Optional branch filter. |
| `JOB_NAME` | `MegaLinter` | Exact job name used for discovery. |
| `RUN_ID` | Automatically discovered | Explicit workflow run identifier. |
| `JOB_ID` | Automatically discovered | Explicit job identifier. |

Variable names are case-sensitive.

## Usage examples

### Discover the latest workflow run

```bash
make run-id
```

### Discover a run on a specific branch

```bash
make run-id BRANCH=feature-branch
```

### Retrieve a job identifier from a historical run

```bash
make job-id RUN_ID=123456789
```

### Retrieve logs from another repository

```bash
make job-log \
    REPO=owner/repository \
    RUN_ID=123456789
```

### Save logs for offline analysis

```bash
make job-log RUN_ID=123456789 > job.log
```

### Inspect configuration

```bash
make debug-common REPO=owner/repository BRANCH=main
```

### Inspect resolved workflow identifiers

```bash
make debug-run REPO=owner/repository BRANCH=main
```

## Using the recipes in other Makefiles

Recipes return identifiers or logs through standard output, allowing their results to be captured by other recipes.

```makefile
example:
	@set -eu; \
	run_id=$$($(MAKE) --no-print-directory run-id); \
	job_id=$$($(MAKE) --no-print-directory job-id RUN_ID="$$run_id"); \
	printf 'Run: %s\nJob: %s\n' "$$run_id" "$$job_id"
```

Explicit identifiers should be preferred for reproducible historical analysis. Automatic discovery selects the latest matching run, which may change between invocations.

## Implementation

- `workflow-runs.mk`: shared configuration and Makefile recipes.
- `jq/run-id.jq`: workflow run selection.
- `jq/job-id.jq`: job selection and ambiguity detection.

GitHub API requests are performed only when required by an invoked recipe, rather than during Makefile initialisation.

## Security and limitations

- The recipes perform read-only GitHub operations.
- Authentication credentials must not be printed or committed.
- Retrieved logs may contain sensitive repository information and should not be committed without review.
- Historical logs are subject to GitHub's retention policy.
- Job names must match exactly when discovering job identifiers.
- A workflow run may not yet have an associated job while queued.
- The latest run is not necessarily the latest successful or completed run.
