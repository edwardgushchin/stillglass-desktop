#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"
STILLGLASS_WORKSPACE_ROOT="$(cd -- "$STILLGLASS_REPO_ROOT/.." && pwd)"

# shellcheck source=../config/upstreams.env
source "$STILLGLASS_REPO_ROOT/config/upstreams.env"
# shellcheck source=../config/components.lock
source "$STILLGLASS_REPO_ROOT/config/components.lock"

check_revision() {
  local label="$1"
  local directory="$2"
  local expected="$3"
  local path="$STILLGLASS_WORKSPACE_ROOT/$directory"
  local actual

  actual="$(git -C "$path" rev-parse HEAD)"
  [[ "$actual" == "$expected" ]] || {
    printf 'FAIL: %s is %s, lock expects %s\n' \
      "$label" "$actual" "$expected" >&2
    return 1
  }

  printf 'PASS: %s revision\n' "$label"
}

check_revision Shell "$STILLGLASS_SHELL_DIR" "$STILLGLASS_SHELL_REV"
check_revision Nautilus "$STILLGLASS_NAUTILUS_DIR" "$STILLGLASS_NAUTILUS_REV"
check_revision GTK "$STILLGLASS_GTK_DIR" "$STILLGLASS_GTK_REV"
check_revision Icons "$STILLGLASS_ICONS_DIR" "$STILLGLASS_ICONS_REV"
check_revision Telegram "$STILLGLASS_TELEGRAM_DIR" "$STILLGLASS_TELEGRAM_REV"

printf 'Stillglass component lock matches the workspace.\n'
