#!/usr/bin/env bash
# Check .editorconfig structure and confirm language defaults resolve.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEFAULTS="$ROOT/lib/defaults.sh"
TARGET="${1:-$ROOT/.editorconfig}"
STATUS=0

report() {
  printf '%-4s %s\n' "$1" "$2"
}

require_file() {
  if [ ! -f "$TARGET" ]; then
    report FAIL "missing file: $TARGET"
    return 1
  fi
  if [ ! -s "$TARGET" ]; then
    report FAIL "empty file: $TARGET"
    return 1
  fi
  return 0
}

check_root_header() {
  if head -n 1 "$TARGET" | grep -qx 'root = true'; then
    report OK "root header present"
    return 0
  fi
  report FAIL "first line must be 'root = true'"
  return 1
}

check_sections() {
  local line number=0 bad=0
  while IFS= read -r line || [ -n "$line" ]; do
    number=$((number + 1))
    case "$line" in
      ''|\#*) continue ;;
    esac
    if printf '%s\n' "$line" | grep -Eq '^\[[^][]+\]$|^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*='; then
      continue
    fi
    report FAIL "line $number: unexpected syntax"
    bad=1
  done < "$TARGET"
  if [ "$bad" -eq 0 ]; then
    report OK "sections and keys parsed"
  fi
  return "$bad"
}

check_indent_sizes() {
  local value bad=0
  while IFS= read -r value; do
    case "$value" in
      tab|unset) continue ;;
    esac
    if ! printf '%s\n' "$value" | grep -Eq '^[0-9]+$'; then
      report FAIL "indent_size must be a number, tab, or unset: $value"
      bad=1
    fi
  done < <(grep -E '^[[:space:]]*indent_size[[:space:]]*=' "$TARGET" | sed 's/.*=[[:space:]]*//')
  if [ "$bad" -eq 0 ]; then
    report OK "indent sizes valid"
  fi
  return "$bad"
}

check_language_defaults() {
  local language bad=0
  for language in python go yaml markdown makefile; do
    if ! "$DEFAULTS" --resolve "$language" >/dev/null 2>&1; then
      report FAIL "cannot resolve defaults for $language"
      bad=1
    fi
  done
  if [ "$bad" -eq 0 ]; then
    report OK "language defaults resolve"
  fi
  return "$bad"
}

main() {
  if ! require_file; then
    exit 1
  fi
  check_root_header || STATUS=1
  check_sections || STATUS=1
  check_indent_sizes || STATUS=1
  check_language_defaults || STATUS=1
  if [ "$STATUS" -eq 0 ]; then
    report OK "editorconfig is consistent"
  fi
  exit "$STATUS"
}

main "$@"
