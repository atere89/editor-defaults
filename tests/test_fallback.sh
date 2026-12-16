#!/usr/bin/env bash
# Confirm unknown languages fall back to the shared defaults.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEFAULTS="$ROOT/lib/defaults.sh"

output="$("$DEFAULTS" --resolve ruby)"

case "$output" in
  *"indent_style=space"*) ;;
  *) printf 'missing space fallback: %s\n' "$output" >&2; exit 1 ;;
esac

case "$output" in
  *"indent_size=4"*) ;;
  *) printf 'missing size fallback: %s\n' "$output" >&2; exit 1 ;;
esac

case "$output" in
  *"trim_trailing=true"*) ;;
  *) printf 'missing trim fallback: %s\n' "$output" >&2; exit 1 ;;
esac

printf 'fallback ok: %s\n' "$output"
