#!/usr/bin/env bash
# Smoke tests for the editor defaults helpers.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEFAULTS="$ROOT/lib/defaults.sh"
CHECKER="$ROOT/bin/check-editorconfig.sh"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT
PASS=0
FAIL=0

assert_contains() {
  local label="$1" needle="$2" haystack="$3"
  case "$haystack" in
    *"$needle"*)
      PASS=$((PASS + 1))
      printf 'ok   %s\n' "$label"
      ;;
    *)
      FAIL=$((FAIL + 1))
      printf 'fail %s\n  missing: %s\n' "$label" "$needle"
      ;;
  esac
}

test_resolve_python() {
  local out
  out="$("$DEFAULTS" --resolve python)"
  assert_contains "python keeps spaces" "indent_style=space" "$out"
  assert_contains "python uses four spaces" "indent_size=4" "$out"
}

test_resolve_go() {
  local out
  out="$("$DEFAULTS" --resolve go)"
  assert_contains "go uses tabs" "indent_style=tab" "$out"
}

test_resolve_makefile() {
  local out
  out="$("$DEFAULTS" --resolve makefile)"
  assert_contains "makefile keeps trailing whitespace" "trim_trailing=false" "$out"
}

test_unknown_language_falls_back() {
  local out
  out="$("$DEFAULTS" --resolve ruby)"
  assert_contains "fallback indent size" "indent_size=4" "$out"
  assert_contains "fallback indent style" "indent_style=space" "$out"
}

test_list_languages() {
  local out
  out="$("$DEFAULTS" --list)"
  assert_contains "lists python" "python" "$out"
  assert_contains "lists yaml" "yaml" "$out"
  assert_contains "lists makefile" "makefile" "$out"
}

test_checker_rejects_missing_root() {
  local sample="$WORKDIR/plain.editorconfig"
  printf '[*]\nindent_size = 4\n' > "$sample"
  if "$CHECKER" "$sample" >/dev/null 2>&1; then
    FAIL=$((FAIL + 1))
    printf 'fail checker rejects missing root header\n'
  else
    PASS=$((PASS + 1))
    printf 'ok   checker rejects missing root header\n'
  fi
}

test_checker_rejects_bad_indent() {
  local sample="$WORKDIR/bad.editorconfig"
  printf 'root = true\n\n[*]\nindent_size = wide\n' > "$sample"
  if "$CHECKER" "$sample" >/dev/null 2>&1; then
    FAIL=$((FAIL + 1))
    printf 'fail checker rejects non numeric indent\n'
  else
    PASS=$((PASS + 1))
    printf 'ok   checker rejects non numeric indent\n'
  fi
}

test_checker_accepts_repo_file() {
  if "$CHECKER" >/dev/null 2>&1; then
    PASS=$((PASS + 1))
    printf 'ok   checker accepts repository file\n'
  else
    FAIL=$((FAIL + 1))
    printf 'fail checker accepts repository file\n'
  fi
}

main() {
  test_resolve_python
  test_resolve_go
  test_resolve_makefile
  test_unknown_language_falls_back
  test_list_languages
  test_checker_rejects_missing_root
  test_checker_rejects_bad_indent
  test_checker_accepts_repo_file
  printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
  [ "$FAIL" -eq 0 ]
}

main "$@"
