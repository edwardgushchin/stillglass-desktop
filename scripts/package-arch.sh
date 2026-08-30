#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_STAGE_ROOT="${STILLGLASS_STAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/stage}"
STILLGLASS_PACKAGE_ROOT="${STILLGLASS_PACKAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/packages/arch}"
STILLGLASS_PACKAGING_ROOT="$STILLGLASS_REPO_ROOT/packaging/arch"
STILLGLASS_FAKEROOT_PATH="${STILLGLASS_FAKEROOT_PATH:-}"

readonly STILLGLASS_COMPONENTS=(shell nautilus gtk-theme icon-theme)
readonly STILLGLASS_MIN_FAKEROOT_VERSION=2.1

usage() {
  cat <<'EOF'
Usage: scripts/package-arch.sh

Create pacman packages from a verified Stillglass staging tree. The script
does not install packages or escalate privileges.

Optional environment:
  STILLGLASS_STAGE_ROOT    Staging directory (default: ./dist/stage)
  STILLGLASS_PACKAGE_ROOT  Package output (default: ./dist/packages/arch)
  STILLGLASS_FAKEROOT_PATH Directory containing compatible fakeroot and faked
EOF
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "required command is missing: $1"
}

configure_fakeroot() {
  local faked_capabilities
  local fakeroot_version
  local version_comparison

  if [[ -n "$STILLGLASS_FAKEROOT_PATH" ]]; then
    STILLGLASS_FAKEROOT_PATH="$(realpath -e -- "$STILLGLASS_FAKEROOT_PATH")"
    [[ -x "$STILLGLASS_FAKEROOT_PATH/fakeroot" ]] || {
      die "fakeroot is missing below $STILLGLASS_FAKEROOT_PATH"
    }
    [[ -x "$STILLGLASS_FAKEROOT_PATH/faked" ]] || {
      die "faked is missing below $STILLGLASS_FAKEROOT_PATH"
    }
    PATH="$STILLGLASS_FAKEROOT_PATH:$PATH"
    export PATH
  fi

  require_command fakeroot
  require_command faked
  fakeroot_version="$(fakeroot -v | awk '$1 == "fakeroot" && $2 == "version" { print $3; exit }')"
  [[ -n "$fakeroot_version" ]] || die 'cannot determine fakeroot version'
  version_comparison="$(vercmp "$fakeroot_version" "$STILLGLASS_MIN_FAKEROOT_VERSION")"
  ((version_comparison >= 0)) || {
    die "fakeroot $fakeroot_version is unsupported; need $STILLGLASS_MIN_FAKEROOT_VERSION or newer"
  }
  faked_capabilities="$(LC_ALL=C faked --help 2>&1 || true)"
  [[ "$faked_capabilities" == *'options for fakeroot: --port'* ]] || {
    die "fakeroot $fakeroot_version must use the TCP IPC backend"
  }

  printf 'Using fakeroot %s (TCP IPC) from %s\n' \
    "$fakeroot_version" "$(command -v fakeroot)"
}

reset_package_root() {
  local root
  root="$(realpath -m -- "$STILLGLASS_PACKAGE_ROOT")"
  [[ "$root" != / ]] || die 'refusing to use / as the package output'
  [[ "$root" == "$(realpath -m -- "$STILLGLASS_REPO_ROOT/dist")/"* ]] || {
    die "package output must stay below $STILLGLASS_REPO_ROOT/dist"
  }

  rm -rf -- "$root"
  mkdir -p -- "$root"
}

create_archive() {
  local stage_name="$1"
  local recipe_name="$2"
  local archive_name="$3"
  local stage_dir="$STILLGLASS_STAGE_ROOT/$stage_name"
  local archive="$STILLGLASS_PACKAGING_ROOT/$recipe_name/$archive_name"

  [[ -f "$stage_dir/.stillglass-component" ]] || {
    die "staged component is missing: $stage_name"
  }

  tar \
    --sort=name \
    --mtime='@0' \
    --owner=0 \
    --group=0 \
    --numeric-owner \
    --exclude='./.stillglass-component' \
    -C "$stage_dir" \
    -cf "$archive" \
    .
}

build_recipe() {
  local recipe_name="$1"
  local recipe_dir="$STILLGLASS_PACKAGING_ROOT/$recipe_name"

  (
    cd -- "$recipe_dir"
    # makepkg already records root ownership through fakeroot; avoid a real
    # chown probe while its ELF tidy pass is active.
    FAKEROOTDONTTRYCHOWN=1 \
      PKGDEST="$STILLGLASS_PACKAGE_ROOT" \
      makepkg --clean --cleanbuild --force
  )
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

require_command makepkg
require_command realpath
require_command tar
require_command vercmp
configure_fakeroot

"$STILLGLASS_SCRIPT_DIR/verify-stage.sh"
reset_package_root

create_archive shell-root shell stillglass-shell-50.4.tar
create_archive nautilus-root nautilus stillglass-nautilus-50.2.2.tar
create_archive gtk-root gtk-theme stillglass-gtk-theme-2026.08.27.tar
create_archive icons-root icon-theme stillglass-icon-theme-2026.08.27.tar

for component in "${STILLGLASS_COMPONENTS[@]}"; do
  printf 'Packaging Stillglass %s...\n' "$component"
  build_recipe "$component"
done

"$STILLGLASS_SCRIPT_DIR/verify-packages.sh"
