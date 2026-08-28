#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_WORKSPACE_ROOT="$(cd -- "$STILLGLASS_REPO_ROOT/.." && pwd)"

# shellcheck source=../config/upstreams.env
source "$STILLGLASS_REPO_ROOT/config/upstreams.env"

show_repo() {
  local label="$1"
  local directory="$2"
  local path="$STILLGLASS_WORKSPACE_ROOT/$directory"

  if [[ ! -d "$path/.git" ]]; then
    printf '%-12s missing: %s\n' "$label" "$path"
    return
  fi

  local branch
  local revision
  local dirty
  branch="$(git -C "$path" branch --show-current)"
  revision="$(git -C "$path" rev-parse --short=12 HEAD)"
  dirty="$(git -C "$path" status --porcelain | wc -l)"
  printf '%-12s %-22s %s dirty=%s\n' "$label" "$branch" "$revision" "$dirty"
}

show_repo Shell "$STILLGLASS_SHELL_DIR"
show_repo Nautilus "$STILLGLASS_NAUTILUS_DIR"
show_repo GTK "$STILLGLASS_GTK_DIR"
show_repo Icons "$STILLGLASS_ICONS_DIR"
show_repo Telegram "$STILLGLASS_TELEGRAM_DIR"
show_repo Desktop "$(basename -- "$STILLGLASS_REPO_ROOT")"
