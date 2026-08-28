#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"

# shellcheck source=../config/components.lock
source "$STILLGLASS_REPO_ROOT/config/components.lock"

bash -n "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"
bash -n "$STILLGLASS_REPO_ROOT/scripts/package-telegram-arch.sh"
bash -n "$STILLGLASS_REPO_ROOT/scripts/verify-packages.sh"

check_recipe_revision() {
  local recipe="$1"
  local expected="$2"
  local actual

  actual="$(
    unset _stillglass_revision
    # shellcheck disable=SC1090
    source "$STILLGLASS_REPO_ROOT/packaging/arch/$recipe/PKGBUILD"
    printf '%s\n' "$_stillglass_revision"
  )"
  [[ "$actual" == "$expected" ]] || {
    printf 'FAIL: %s recipe pins %s, expected %s\n' \
      "$recipe" "$actual" "$expected" >&2
    exit 1
  }

  (
    cd -- "$STILLGLASS_REPO_ROOT/packaging/arch/$recipe"
    makepkg --printsrcinfo >/dev/null
  )
}

check_recipe_revision shell "$STILLGLASS_SHELL_REV"
check_recipe_revision nautilus "$STILLGLASS_NAUTILUS_REV"
check_recipe_revision gtk-theme "$STILLGLASS_GTK_REV"
check_recipe_revision icon-theme "$STILLGLASS_ICONS_REV"

(
  cd -- "$STILLGLASS_REPO_ROOT/packaging/arch/telegram"
  makepkg --printsrcinfo >/dev/null
)

grep -Fq 'botWebViewShellShadowPadding: margins(0px, 0px, 0px, 0px);' \
  "$STILLGLASS_REPO_ROOT/packaging/arch/telegram/0001-linux-mini-app-remove-shadow-gutter.patch" || {
    printf 'FAIL: Telegram recipe does not remove the external shell shadow gutter\n' >&2
    exit 1
  }

if grep -Eq '(^|[[:space:]])(sudo|pkexec)([[:space:]]|$)' \
  "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"; then
  printf 'FAIL: packaging must not escalate privileges\n' >&2
  exit 1
fi

if grep -Eq '(^|[[:space:]])(sudo|pkexec)([[:space:]]|$)' \
  "$STILLGLASS_REPO_ROOT/scripts/package-telegram-arch.sh"; then
  printf 'FAIL: Telegram packaging must not escalate privileges\n' >&2
  exit 1
fi

printf 'Stillglass packaging contract is valid.\n'
