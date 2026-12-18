# editor-defaults

Editor defaults for indentation, trailing whitespace, and final newlines, with per-language overrides in `.editorconfig`.

## Quick start

Run the audit against this checkout:

```sh
scripts/audit-whitespace.sh .
```

Expected clean output:

```text
checked 6 files
no whitespace issues
```

Point it at another tree:

```sh
scripts/audit-whitespace.sh ../project
```

Exit codes: `0` clean, `1` issues found, `2` bad arguments.

## What it sets

`.editorconfig` is the entry point. The base stays boring:

- LF line endings
- UTF-8 charset
- final newline inserted
- trailing whitespace trimmed
- two-space indent by default

Per-language overrides live in the same file. `config/editor-defaults.json` mirrors them for tooling.

## Per-language overrides

| Language | Indent | Notes |
| --- | --- | --- |
| Python | 4 spaces | no tabs |
| Go | tabs | width 1 |
| Makefile | tabs | trailing whitespace kept |
| Markdown | 2 spaces | trailing whitespace kept |
| Shell | 2 spaces | switch_case_indent |

The JSON file is the machine-readable copy. Keep both files in sync when adding a language.

## Audit behaviour

`scripts/audit-whitespace.sh` walks text files with known extensions and reports:

- trailing spaces or tabs
- a missing final newline

It skips `.git` and unknown file types. It never rewrites files, so it is safe in CI.

## Tests

```sh
tests/check-defaults.sh
```

The test creates a clean file and a dirty file in a temporary directory, then checks the audit exit codes and messages.

## Files

- `.editorconfig` - editor defaults and language overrides
- `config/editor-defaults.json` - tooling-friendly mirror
- `scripts/audit-whitespace.sh` - read-only audit
- `tests/check-defaults.sh` - regression test

## Caveats

The audit checks whitespace, not indent width. Your editor still owns formatting. The Makefile and Markdown overrides intentionally keep trailing whitespace where it is meaningful.

## License

MIT. See `LICENSE`.
