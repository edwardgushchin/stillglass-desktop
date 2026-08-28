#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"
STILLGLASS_WORKSPACE_ROOT="$(cd -- "$STILLGLASS_REPO_ROOT/.." && pwd)"

# shellcheck source=../config/upstreams.env
source "$STILLGLASS_REPO_ROOT/config/upstreams.env"

check_repo() {
  local label="$1"
  local directory="$2"
  local upstream="$3"
  local branch="$4"
  local base="$5"
  local path="$STILLGLASS_WORKSPACE_ROOT/$directory"

  [[ -d "$path/.git" ]] || {
    printf 'FAIL: %s repository is missing: %s\n' "$label" "$path" >&2
    return 1
  }

  local actual_upstream
  actual_upstream="$(git -C "$path" remote get-url upstream)"
  [[ "$actual_upstream" == "$upstream" ]] || {
    printf 'FAIL: %s upstream is %s, expected %s\n' \
      "$label" "$actual_upstream" "$upstream" >&2
    return 1
  }

  local actual_branch
  actual_branch="$(git -C "$path" branch --show-current)"
  [[ "$actual_branch" == "$branch" ]] || {
    printf 'FAIL: %s branch is %s, expected %s\n' \
      "$label" "$actual_branch" "$branch" >&2
    return 1
  }

  git -C "$path" cat-file -e "$base^{commit}"
  git -C "$path" merge-base --is-ancestor "$base" HEAD || {
    printf 'FAIL: %s base %s is not an ancestor of HEAD\n' "$label" "$base" >&2
    return 1
  }

  printf 'PASS: %s\n' "$label"
}

check_repo Shell "$STILLGLASS_SHELL_DIR" "$STILLGLASS_SHELL_UPSTREAM" \
  "$STILLGLASS_SHELL_BRANCH" "$STILLGLASS_SHELL_BASE"
check_repo Nautilus "$STILLGLASS_NAUTILUS_DIR" "$STILLGLASS_NAUTILUS_UPSTREAM" \
  "$STILLGLASS_NAUTILUS_BRANCH" "$STILLGLASS_NAUTILUS_BASE"
check_repo GTK "$STILLGLASS_GTK_DIR" "$STILLGLASS_GTK_UPSTREAM" \
  "$STILLGLASS_GTK_BRANCH" "$STILLGLASS_GTK_BASE"
check_repo Icons "$STILLGLASS_ICONS_DIR" "$STILLGLASS_ICONS_UPSTREAM" \
  "$STILLGLASS_ICONS_BRANCH" "$STILLGLASS_ICONS_BASE"
check_repo Telegram "$STILLGLASS_TELEGRAM_DIR" "$STILLGLASS_TELEGRAM_UPSTREAM" \
  "$STILLGLASS_TELEGRAM_BRANCH" "$STILLGLASS_TELEGRAM_BASE"

printf 'Stillglass workspace layout is valid.\n'
