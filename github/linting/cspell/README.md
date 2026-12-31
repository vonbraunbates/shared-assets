# Spelling maintenance utilities

Currently, these utilities support CSpell dictionary maintenance using local logs or historical GitHub Actions workflow runs.

## Prerequisites

- GNU Make
- Bash
- AWK
- Standard Unix utilities

For retrieving GitHub Actions logs:

- GitHub CLI (`gh`)
- Jq (`jq`)
- Authenticated GitHub CLI session with access to the target repository

GitHub Actions log retrieval uses the [common GitHub utilities](../common/README.md).

## Quick start

### 1. Extract candidate words

Retrieve unknown words from a GitHub Actions run:

```bash
make cspell-words \
    REPO=owner/repository \
    RUN_ID=123456789
```

Alternatively, parse an existing local log:

```bash
make cspell-words LOG_FILE=/path/to/cspell.log
```

By default, unique candidate words are written to:

```text
outputs/cspell-candidates.txt
```

### 2. Review the candidates

Inspect the generated candidate file using a text editor.

Remove obvious spelling mistakes and correct them in the original source files rather than adding them to a dictionary.

### 3. Update the project dictionary

Interactively review the remaining candidates:

```bash
make cspell-review \
    CSPELL_DICTIONARY=/path/to/project/words.txt
```

For each unknown word:

| Response | Behaviour |
|---|---|
| `y` | Accept the word into the dictionary. |
| `n` or Enter | Skip the word. |
| `q` | End the review. |

Existing dictionary entries are not added again.

Review the resulting dictionary changes before committing them.

## Makefile recipes

| Recipe | Description |
|---|---|
| `make help` | Display available recipes and configuration variables. |
| `make cspell-extract` | Extract unique unknown words to standard output. |
| `make cspell-words` | Generate a candidate words file. |
| `make cspell-review` | Interactively review candidates and update a dictionary. |
| `make debug-cspell` | Display configuration and check required script paths. |

Additional workflow retrieval and debugging recipes are inherited from the common Makefile.

## Configuration variables

| Variable | Default | Description |
|---|---|---|
| `REPO` | Current repository | Target GitHub repository. |
| `WORKFLOW` | `mega-linter.yml` | Workflow filename or identifier. |
| `BRANCH` | Unspecified | Optional branch filter. |
| `RUN_ID` | Automatically discovered | Explicit workflow run identifier. |
| `JOB_ID` | Automatically discovered | Explicit job identifier. |
| `JOB_NAME` | `MegaLinter` | Job name used for discovery. |
| `LOG_FILE` | Unspecified | Local log file instead of GitHub Actions logs. |
| `OUTPUT_DIR` | `outputs` | Generated output directory. |
| `CSPELL_CANDIDATES` | `$(OUTPUT_DIR)/cspell-candidates.txt` | Candidate words file. |
| `CSPELL_DICTIONARY` | Unspecified | Dictionary to update. |
| `AWK` | `awk` | AWK executable. |

Variable names are case-sensitive.

The dictionary path must be explicitly supplied when running `cspell-review`, preventing accidental modification of another repository's dictionary.

## Dictionary configuration

See the [CSpell dictionaries documentation](../../cspell/README.md) for instructions on registering shared and repository-specific dictionaries, including MegaLinter configuration.

## Implementation

The Makefile handles orchestration. Log parsing and interactive dictionary maintenance are implemented in separate scripts.

```text
linting/
├── Makefile
├── README.md
├── outputs/
├── scripts/
│   ├── awk/
│   │   └── cspell-words.awk
│   └── bash/
│       └── cspell-review.sh
└── tests/
```

The candidate file is generated separately from the interactive review. Reviewing candidates does not retrieve workflow logs again or overwrite manual changes to the candidate list.

## Testing

Tests should use synthetic logs and temporary dictionaries to verify:

- Unknown word extraction.
- Sorting and deduplication.
- Handling of malformed and empty logs.
- Dictionary acceptance and rejection.
- Preservation of existing dictionary entries.
- Failure handling and repeated execution.

Tests must not modify production dictionaries or require access to private GitHub repositories.

## Security

- Words are never automatically accepted into dictionaries.
- Changes are not automatically committed or pushed.
- Generated candidate files and downloaded logs must not be committed.
- Review terminology before promoting it into a public shared dictionary.
- GitHub API operations are read-only.

## Known limitations

- Extraction depends on the CSpell diagnostic output format.
- Truncated MegaLinter PR comments may omit unknown words.
- Use complete job logs or linter report artifacts wherever possible.
- Candidate extraction does not distinguish technical vocabulary from genuine spelling mistakes.
- Dictionary updates require human review.
