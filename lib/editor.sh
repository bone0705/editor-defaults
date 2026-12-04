#!/usr/bin/env bash
# Shared helpers for installing editor defaults.

set -u

readonly DEFAULT_TARGET="${HOME}/.editorconfig"

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Link or copy the repository .editorconfig into place.

Options:
  --target PATH  Destination file (default: $HOME/.editorconfig)
  --copy         Copy instead of symlink
  --dry-run      Print actions without touching the filesystem
  --help         Show this message
EOF
}

die() {
  printf 'editor-defaults: error: %s\n' "$*" >&2
  exit 1
}

log() {
  printf 'editor-defaults: %s\n' "$*"
}

require_file() {
  local path="$1"
  [ -f "$path" ] || die "missing file: ${path}"
}

backup_target() {
  local target="$1"
  local stamp
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    stamp="$(date -u +%Y%m%dT%H%M%SZ)"
    mv "$target" "${target}.bak.${stamp}"
    log "backed up ${target} to ${target}.bak.${stamp}"
  fi
}

link_editorconfig() {
  local source="$1"
  local target="$2"
  local dry_run="$3"
  if [ "$dry_run" = "1" ]; then
    log "would link ${target} -> ${source}"
    return 0
  fi
  mkdir -p "$(dirname "$target")"
  backup_target "$target"
  ln -sfn "$source" "$target"
  log "linked ${target} -> ${source}"
}

copy_editorconfig() {
  local source="$1"
  local target="$2"
  local dry_run="$3"
  if [ "$dry_run" = "1" ]; then
    log "would copy ${source} to ${target}"
    return 0
  fi
  mkdir -p "$(dirname "$target")"
  backup_target "$target"
  cp "$source" "$target"
  log "copied ${source} to ${target}"
}
