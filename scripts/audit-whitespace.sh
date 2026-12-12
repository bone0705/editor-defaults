#!/usr/bin/env bash
set -euo pipefail

ROOT="."
FAIL=0
CHECKED=0

usage() {
  cat <<'EOF'
Usage: audit-whitespace.sh [PATH]

Check text files for CRLF endings, trailing spaces, and missing final newlines.
Skips .git and binary-looking files.
EOF
}

is_text() {
  local file="$1"
  [ -f "$file" ] || return 1
  case "$file" in
    *.png|*.jpg|*.jpeg|*.gif|*.pdf|*.zip|*.gz|*.woff|*.woff2) return 1 ;;
  esac
  if LC_ALL=C grep -q $'\000' "$file" 2>/dev/null; then
    return 1
  fi
  return 0
}

report() {
  local file="$1"
  local message="$2"
  printf '%s: %s\n' "$message" "$file"
  FAIL=1
}

check_file() {
  local file="$1"
  local line_no=0
  local line
  local last=""
  CHECKED=$((CHECKED + 1))
  if LC_ALL=C grep -q $'\r' "$file" 2>/dev/null; then
    report "$file" "CRLF ending"
  fi
  while IFS= read -r line || [ -n "$line" ]; do
    line_no=$((line_no + 1))
    case "$line" in
      *[[:space:]])
        report "$file" "trailing whitespace at line ${line_no}"
        ;;
    esac
    last="$line"
  done < "$file"
  if [ -s "$file" ] && [ -n "$last" ]; then
    if [ "$(tail -c 1 "$file" | wc -l)" -eq 0 ]; then
      report "$file" "missing final newline"
    fi
  fi
}

main() {
  if [ "$#" -gt 1 ]; then
    usage >&2
    exit 2
  fi
  if [ "$#" -eq 1 ]; then
    case "$1" in
      -h|--help) usage; exit 0 ;;
      *) ROOT="$1" ;;
    esac
  fi
  [ -e "$ROOT" ] || { printf 'audit-whitespace: missing path: %s\n' "$ROOT" >&2; exit 2; }
  while IFS= read -r -d '' file; do
    if is_text "$file"; then
      check_file "$file"
    fi
  done < <(find "$ROOT" -type f -not -path '*/.git/*' -print0)
  if [ "$FAIL" -ne 0 ]; then
    printf 'audit-whitespace: %s file(s) checked, issues found\n' "$CHECKED" >&2
    exit 1
  fi
  printf 'audit-whitespace: %s file(s) checked, clean\n' "$CHECKED"
}

main "$@"
