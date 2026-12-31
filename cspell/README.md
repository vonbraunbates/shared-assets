# CSpell dictionaries

Reusable specialist vocabulary for technical documentation, academic publications and software development.

These dictionaries supplement CSpell's existing dictionaries and can be used independently of GitHub Actions or MegaLinter.

## Available dictionaries

| Dictionary | Description |
|---|---|
| [LaTeX](dictionaries/latex.txt) | TeX and LaTeX commands, packages, distributions, compilation utilities and specialist editors. |

## Quick start

Add `shared-assets` to the consuming repository, for example as a Git submodule:

```bash
git submodule add \
    https://github.com/vonbraunbates/shared-assets.git \
    external/shared-assets
```

Register the required dictionaries in the consuming repository's `.cspell.config.yml`:

```yaml
dictionaryDefinitions:
  - name: shared-latex
    path: external/shared-assets/cspell/dictionaries/latex.txt
    addWords: false

dictionaries:
  - shared-latex
```

Adjust the dictionary path relative to the CSpell configuration file.

Merge these entries with any existing dictionary definitions and selections.

### Repository-specific vocabulary

Maintain a separate dictionary for terminology that is not generally applicable:

```yaml
dictionaryDefinitions:
  - name: shared-latex
    path: external/shared-assets/cspell/dictionaries/latex.txt
    addWords: false

  - name: project-words
    path: .github/linters/cspell-words.txt
    addWords: true

dictionaries:
  - shared-latex
  - project-words
```

This separates reusable vocabulary from repository-specific terminology.

### Local usage

Run CSpell using the repository configuration:

```bash
cspell --config .cspell.config.yml "**/*.tex"
```

The same dictionary configuration can be used by compatible editor integrations.

### MegaLinter usage

When using CSpell through MegaLinter, ensure `SPELL_CSPELL` is available and enabled.

In `.mega-linter.yml`, specify the CSpell configuration:

```yaml
SPELL_CSPELL_CONFIG_FILE: .cspell.config.yml
```

If the dictionaries are supplied through a Git submodule, ensure the GitHub Actions checkout step retrieves it:

```yaml
with:
  fetch-depth: 0
  persist-credentials: false
  submodules: recursive
```

No changes to the MegaLinter container image are required.

## Maintaining dictionaries

Dictionaries contain one word per line and should be sorted and deduplicated.

Include only vocabulary relevant to the dictionary's stated subject. Avoid:

- Genuine spelling mistakes.
- Repository-specific identifiers.
- Personal names.
- Confidential or organisation-specific terminology.
- Unnecessary duplication of existing CSpell dictionaries.

Validate dictionary ordering and uniqueness using:

```bash
LC_ALL=C sort -cu dictionaries/latex.txt
```

Review additions through the normal pull request process.

## Dictionary maintenance utilities

The [linting utilities](../github/linting/README.md) provide Makefile recipes for extracting unknown words from CSpell reports and interactively updating project dictionaries.

Review project-specific vocabulary periodically and promote generally applicable words into the appropriate shared dictionary.

## References

- [CSpell documentation](https://cspell.org/)
- [CSpell custom dictionaries](https://cspell.org/docs/dictionaries/custom-dictionaries/)
- [MegaLinter CSpell descriptor](https://megalinter.io/latest/descriptors/spell_cspell/)
