#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_PACKAGE_ROOT="${STILLGLASS_PACKAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/packages/arch}"
STILLGLASS_RECIPE="$STILLGLASS_REPO_ROOT/packaging/arch/telegram"

usage() {
  cat <<'EOF'
Usage: scripts/package-telegram-arch.sh

Build the pinned Telegram Desktop package with the Stillglass Mini App frame
patch. The script never installs packages or escalates privileges.

Optional environment:
  STILLGLASS_PACKAGE_ROOT  Package output (default: ./dist/packages/arch)
EOF
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

if (($# > 0)); then
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    *) die "unknown argument: $1" ;;
  esac
fi

command -v makepkg >/dev/null 2>&1 || die 'required command is missing: makepkg'
mkdir -p -- "$STILLGLASS_PACKAGE_ROOT"

(
  cd -- "$STILLGLASS_RECIPE"
  PKGDEST="$STILLGLASS_PACKAGE_ROOT" \
    makepkg --clean --cleanbuild --force
)

package="$STILLGLASS_PACKAGE_ROOT/telegram-desktop-7.0.9-4.2-x86_64.pkg.tar.zst"
[[ -f "$package" ]] || die "expected package was not created: $package"
printf 'Telegram package ready: %s\n' "$package"
