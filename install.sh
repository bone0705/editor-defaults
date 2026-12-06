#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/editor.sh
source "${SCRIPT_DIR}/lib/editor.sh"

TARGET="$DEFAULT_TARGET"
MODE="link"
DRY_RUN=0

parse_args() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --target)
        [ "$#" -ge 2 ] || die "--target needs a path"
        TARGET="$2"
        shift 2
        ;;
      --copy)
        MODE="copy"
        shift
        ;;
      --dry-run)
        DRY_RUN=1
        shift
        ;;
      --help|-h)
        usage
        exit 0
        ;;
      *)
        die "unknown option: $1"
        ;;
    esac
  done
}

main() {
  local source="${SCRIPT_DIR}/.editorconfig"
  parse_args "$@"
  require_file "$source"
  log "source ${source}"
  if [ "$MODE" = "copy" ]; then
    copy_editorconfig "$source" "$TARGET" "$DRY_RUN"
  else
    link_editorconfig "$source" "$TARGET" "$DRY_RUN"
  fi
}

main "$@"
