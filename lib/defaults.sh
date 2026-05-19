#!/usr/bin/env bash
# Resolve per-language editor defaults from config/overrides.yml.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEFAULTS_FILE="${EDITOR_DEFAULTS_FILE:-$SCRIPT_DIR/../config/overrides.yml}"

fail() {
  printf 'error: %s\n' "$1" >&2
  exit 2
}

lookup_key() {
  local language="$1"
  local key="$2"
  awk -v lang="$language" -v key="$key" '
    $0 == "  " lang ":" { inside = 1; next }
    inside && /^  [a-z0-9_-]+:$/ { inside = 0 }
    inside && $1 == key ":" { print $2; exit }
  ' "$DEFAULTS_FILE"
}

list_languages() {
  awk '/^  [a-z0-9_-]+:$/ { sub(/:$/, "", $1); print $1 }' "$DEFAULTS_FILE"
}

resolve() {
  local language="${1:-}"
  [ -n "$language" ] || fail "language name required"
  local style size trim
  style="$(lookup_key "$language" indent_style)"
  size="$(lookup_key "$language" indent_size)"
  trim="$(lookup_key "$language" trim_trailing)"
  printf 'language=%s indent_style=%s indent_size=%s trim_trailing=%s\n' \
    "$language" "${style:-space}" "${size:-4}" "${trim:-true}"
}

usage() {
  cat <<'EOF'
usage: defaults.sh --list
       defaults.sh --resolve <language>
EOF
}

main() {
  case "${1:-}" in
    --list) list_languages ;;
    --resolve)
      shift
      resolve "${1:-}"
      ;;
    -h|--help) usage ;;
    *) usage >&2; exit 2 ;;
  esac
}

main "$@"
