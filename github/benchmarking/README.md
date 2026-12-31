# GitHub Actions benchmarking

Reusable utilities for measuring the performance of container-based GitHub Actions workflows, with particular support for comparing standard and custom MegaLinter flavours.

The utilities retrieve historical workflow metadata, analyse job logs and inspect container image manifests without requiring a running Docker engine.

## Prerequisites

- GNU Make
- GitHub CLI (`gh`)
- Jq (`jq`)
- AWK
- Skopeo (`skopeo`)
- Authenticated GitHub CLI session with access to the target repository

The Makefile also depends on the [common GitHub Actions utilities](../common/README.md).

## Quick start

From this directory, benchmark the latest matching workflow run:

```bash
make benchmark-run
```

Benchmark a specific historical run:

```bash
make benchmark-run RUN_ID=123456789
```

Benchmark a workflow in another repository:

```bash
make benchmark-run REPO=owner/repository RUN_ID=123456789
```

Save the results for subsequent analysis:

```bash
make benchmark-run RUN_ID=123456789 > benchmark.tsv
```

## Makefile recipes

### Benchmarking

| Recipe | Description |
|---|---|
| `make benchmark-run` | Generate the combined performance report. |
| `make benchmark-pull` | Measure container pull attempts, retries and durations. |
| `make image-ref` | Extract the container image reference from the job log. |
| `make image-size` | Calculate the compressed container layer size using Skopeo. |
| `make debug-benchmark` | Display effective configuration and verify required script paths. |

### Common utilities

The following recipes are inherited from the common Makefile:

| Recipe | Description |
|---|---|
| `make run-id` | Discover the latest matching workflow run. |
| `make job-id` | Discover the matching job within a workflow run. |
| `make job-log` | Retrieve the complete job log. |
| `make debug` | Display shared configuration without querying GitHub. |
| `make debug-run` | Display configuration and resolve workflow and job identifiers. |

See the [common utilities documentation](../common/README.md) for further details.

## Configuration variables

All variables can be overridden when invoking Make. Variable names are case-sensitive.

| Variable | Default | Description |
|---|---|---|
| `REPO` | Current repository | Target repository in `OWNER/REPO` format. |
| `WORKFLOW` | `mega-linter.yml` | Workflow filename or identifier. |
| `BRANCH` | Unspecified | Optional branch filter. |
| `JOB_NAME` | `MegaLinter` | Exact job name used for discovery. |
| `RUN_ID` | Automatically discovered | Explicit workflow run identifier. |
| `JOB_ID` | Automatically discovered | Explicit job identifier. |
| `IMAGE` | Automatically discovered | Explicit container image reference. |
| `GH` | `gh` | GitHub CLI executable. |
| `JQ` | `jq` | Jq executable. |
| `AWK` | `awk` | AWK executable. |
| `SKOPEO` | `skopeo` | Skopeo executable. |

Explicit run and job identifiers are recommended for reproducible historical comparisons.

## Performance metrics

### Workflow execution

| Metric | Description |
|---|---|
| Total job duration | Elapsed time between job start and completion. |
| Container preparation | Duration of recognised container preparation steps, where available. |
| MegaLinter duration | Duration of the MegaLinter execution step. |
| Step duration | Elapsed time for each individual workflow step. |
| Conclusion | Reported success, failure or other outcome. |

### Container pull performance

| Metric | Description |
|---|---|
| Pull attempts | Number of Docker pull commands issued. |
| Pull retries | Number of additional pull attempts after the initial attempt. |
| Successful pull duration | Time between the final pull command and digest confirmation. |
| Total pull overhead | Time between the first pull command and digest confirmation. |
| Retry overhead | Time spent before the final pull attempt, including retry delays. |

Pull durations are derived from GitHub Actions log timestamps. Digest confirmation is used as a proxy for pull completion.

### Container image size

Skopeo retrieves the image manifest without downloading the container layers.

The reported compressed layer size represents the sum of the compressed layer sizes declared in the manifest, expressed in bytes and MiB.

This is not equivalent to the extracted image size, peak runner disk usage or actual network transfer volume.

## Usage examples

### Benchmark a particular branch

```bash
make benchmark-run BRANCH=feature-branch
```

### Compare standard and custom MegaLinter flavours

```bash
make benchmark-run RUN_ID="$RUN_ID_ALL" > benchmark-all.tsv

make benchmark-run RUN_ID="$RUN_ID_CUSTOM" > benchmark-custom.tsv
```

### Investigate container pull retries

```bash
make benchmark-pull RUN_ID=123456789
```

### Retrieve the image used by a historical run

```bash
make image-ref RUN_ID=123456789
```

### Inspect an image independently of a workflow run

```bash
make image-size IMAGE=ghcr.io/oxsecurity/megalinter:v10.2.0
```

Prefer digest-pinned image references where available.

### Diagnose configuration and script paths

```bash
make debug-benchmark REPO=owner/repository BRANCH=main
```

This recipe does not make GitHub API requests.

## Benchmarking methodology

For meaningful comparisons between container images or MegaLinter flavours, keep the following conditions consistent:

- Upstream MegaLinter version.
- Source files and repository commit, where practicable.
- Enabled linters and linter configuration.
- Number of files analysed.
- Runner operating system and architecture.
- Workflow trigger and checkout configuration.

Repeat measurements where possible to account for network variability, runner performance and image caching.

Record the workflow run ID, run attempt, job ID and container digest alongside benchmark results.

Distinguish improvements in container startup time from differences in the linting workload itself.

## Implementation

The Makefile handles orchestration and configuration. Data extraction and transformation are implemented in separate AWK and Jq scripts.

```text
benchmarking/
├── Makefile
├── README.md
└── scripts/
    ├── awk/
    │   └── pull-events.awk
    └── jq/
        ├── benchmark-pull.jq
        ├── benchmark-steps.jq
        ├── benchmark-summary.jq
        └── image-size.jq
```

Shared GitHub CLI operations are maintained in the `../common/` directory.

GitHub API requests and container registry queries are performed only when required by an invoked recipe.

## Security

- GitHub operations are read-only.
- Container inspection does not require executing the image
