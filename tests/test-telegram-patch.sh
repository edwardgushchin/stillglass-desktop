#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"
STILLGLASS_WORKSPACE_ROOT="$(cd -- "$STILLGLASS_REPO_ROOT/.." && pwd)"

# shellcheck source=../config/upstreams.env
source "$STILLGLASS_REPO_ROOT/config/upstreams.env"
# shellcheck source=../config/components.lock
source "$STILLGLASS_REPO_ROOT/config/components.lock"

readonly STILLGLASS_TELEGRAM_REPO="$STILLGLASS_WORKSPACE_ROOT/$STILLGLASS_TELEGRAM_DIR"
readonly STILLGLASS_TELEGRAM_PATCH="$STILLGLASS_REPO_ROOT/packaging/arch/telegram/0001-linux-mini-app-remove-shadow-gutter.patch"
readonly STILLGLASS_TELEGRAM_PATHS=(
  Telegram/Resources/bot_webview_shell_html/page.css
  Telegram/SourceFiles/payments/ui/payments.style
)

stillglass_generated_patch="$(mktemp /tmp/stillglass-telegram-patch.XXXXXX)"
trap 'rm -f -- "$stillglass_generated_patch"' EXIT

git -C "$STILLGLASS_TELEGRAM_REPO" diff --binary \
  "$STILLGLASS_TELEGRAM_BASE..$STILLGLASS_TELEGRAM_REV" -- \
  "${STILLGLASS_TELEGRAM_PATHS[@]}" >"$stillglass_generated_patch"

if ! cmp --silent "$stillglass_generated_patch" "$STILLGLASS_TELEGRAM_PATCH"; then
  diff -u "$STILLGLASS_TELEGRAM_PATCH" "$stillglass_generated_patch" || true
  printf 'FAIL: packaged Telegram patch differs from source commit %s\n' \
    "$STILLGLASS_TELEGRAM_REV" >&2
  exit 1
fi

printf 'PASS: Telegram source commit matches packaged patch\n'
