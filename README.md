# editor-defaults

Editor settings for a polyglot workspace: one EditorConfig baseline for
indentation and whitespace, plus a small shell resolver that reports the
effective rules for a given language.

## Why this exists

Most repos pick a single indent width and hope every editor agrees. Here the
baseline lives in `.editorconfig`, the per-language overrides live in
`config/overrides.yml`, and `lib/defaults.sh` is the one place that decides
which value wins.

## What it covers

- Baseline for all files: utf-8, lf, final newline, trimmed trailing whitespace.
- Space indentation at width 4 for shell, tests, and general files.
- Tab indentation for Go and Makefile targets, with width 8 for Makefiles.
- Width 2 for YAML and Markdown, trailing whitespace allowed in Markdown.
- Unknown languages fall back to space/4/trim instead of failing.

## Usage

```sh
./bin/check-editorconfig.sh
./lib/defaults.sh --resolve python
./lib/defaults.sh --resolve makefile
./lib/defaults.sh --list
```

Sample output:

```
OK   root header present
OK   sections and keys parsed
OK   indent sizes valid
OK   language defaults resolve
OK   editorconfig is consistent

language=makefile indent_style=tab indent_size=8 trim_trailing=false
```

## Edge cases

- Makefile recipes keep tabs and trailing whitespace.
- Markdown never gets trailing whitespace stripped automatically.
- A language missing from the override file returns the defaults block.
- The checker accepts an explicit path, so CI can lint a generated file.

## Caveats

EditorConfig support varies by editor plugin; the resolver mirrors the same
rules but does not rewrite files. Keep `config/overrides.yml` flat: the parser
reads one key per line and ignores comments and blank lines.

## Tests

```sh
./tests/run-tests.sh
```
