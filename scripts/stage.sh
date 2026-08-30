#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_WORKSPACE_ROOT="$(cd -- "$STILLGLASS_REPO_ROOT/.." && pwd)"
STILLGLASS_BUILD_ROOT="${STILLGLASS_BUILD_ROOT:-$STILLGLASS_REPO_ROOT/build}"
STILLGLASS_STAGE_ROOT="${STILLGLASS_STAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/stage}"

# shellcheck source=../config/upstreams.env
source "$STILLGLASS_REPO_ROOT/config/upstreams.env"
# shellcheck source=../config/components.lock
source "$STILLGLASS_REPO_ROOT/config/components.lock"

readonly STILLGLASS_COMPONENTS=(shell nautilus gtk icons)

usage() {
  cat <<'EOF'
Usage: scripts/stage.sh [--list] [COMPONENT ...]

Build one or more Stillglass components into an isolated staging tree.
With no component arguments, all components are built.

Components: shell nautilus gtk icons

Optional environment:
  STILLGLASS_BUILD_ROOT  Build directory (default: ./build)
  STILLGLASS_STAGE_ROOT  Staging directory (default: ./dist/stage)
EOF
}

list_components() {
  printf '%s\n' "${STILLGLASS_COMPONENTS[@]}"
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "required command is missing: $1"
}

is_component() {
  local candidate="$1"
  local component

  for component in "${STILLGLASS_COMPONENTS[@]}"; do
    [[ "$candidate" == "$component" ]] && return 0
  done

  return 1
}

reset_below() {
  local root
  local target
  root="$(realpath -m -- "$1")"
  target="$(realpath -m -- "$2")"

  [[ "$root" != / ]] || die 'refusing to use / as a generated-output root'
  [[ "$target" == "$root/"* ]] || {
    die "refusing to reset a path outside $root: $target"
  }

  rm -rf -- "$target"
  mkdir -p -- "$target"
}

component_revision() {
  case "$1" in
    shell) printf '%s\n' "$STILLGLASS_SHELL_REV" ;;
    nautilus) printf '%s\n' "$STILLGLASS_NAUTILUS_REV" ;;
    gtk) printf '%s\n' "$STILLGLASS_GTK_REV" ;;
    icons) printf '%s\n' "$STILLGLASS_ICONS_REV" ;;
    *) die "unknown component: $1" ;;
  esac
}

component_source() {
  case "$1" in
    shell) printf '%s/%s\n' "$STILLGLASS_WORKSPACE_ROOT" "$STILLGLASS_SHELL_DIR" ;;
    nautilus) printf '%s/%s\n' "$STILLGLASS_WORKSPACE_ROOT" "$STILLGLASS_NAUTILUS_DIR" ;;
    gtk) printf '%s/%s\n' "$STILLGLASS_WORKSPACE_ROOT" "$STILLGLASS_GTK_DIR" ;;
    icons) printf '%s/%s\n' "$STILLGLASS_WORKSPACE_ROOT" "$STILLGLASS_ICONS_DIR" ;;
    *) die "unknown component: $1" ;;
  esac
}

write_manifest() {
  local component="$1"
  local stage_dir="$2"
  local source_dir
  local expected_revision
  local actual_revision

  source_dir="$(component_source "$component")"
  expected_revision="$(component_revision "$component")"
  actual_revision="$(git -C "$source_dir" rev-parse HEAD)"
  [[ "$actual_revision" == "$expected_revision" ]] || {
    die "$component is $actual_revision, lock expects $expected_revision"
  }

  printf 'STILLGLASS_COMPONENT=%s\nSTILLGLASS_REVISION=%s\n' \
    "$component" "$actual_revision" >"$stage_dir/.stillglass-component"
}

build_shell() {
  local source_dir
  local build_dir="$STILLGLASS_BUILD_ROOT/shell"
  local stage_dir="$STILLGLASS_STAGE_ROOT/shell-root"
  source_dir="$(component_source shell)"

  require_command meson
  reset_below "$STILLGLASS_BUILD_ROOT" "$build_dir"
  reset_below "$STILLGLASS_STAGE_ROOT" "$stage_dir"

  meson setup "$build_dir" "$source_dir" --prefix=/usr --libexecdir=lib \
    -Dman=false -Dtests=false
  meson compile -C "$build_dir"
  DESTDIR="$stage_dir" meson install -C "$build_dir" --no-rebuild
  write_manifest shell "$stage_dir"
}

build_nautilus() {
  local source_dir
  local build_dir="$STILLGLASS_BUILD_ROOT/nautilus"
  local stage_dir="$STILLGLASS_STAGE_ROOT/nautilus-root"
  source_dir="$(component_source nautilus)"

  require_command meson
  require_command blueprint-compiler
  reset_below "$STILLGLASS_BUILD_ROOT" "$build_dir"
  reset_below "$STILLGLASS_STAGE_ROOT" "$stage_dir"

  meson setup "$build_dir" "$source_dir" --prefix=/usr \
    -Dtests=none -Dselinux=disabled
  meson compile -C "$build_dir"
  DESTDIR="$stage_dir" meson install -C "$build_dir" --no-rebuild
  write_manifest nautilus "$stage_dir"
}

build_gtk() {
  local source_dir
  local stage_dir="$STILLGLASS_STAGE_ROOT/gtk-root"
  source_dir="$(component_source gtk)"

  require_command sassc
  reset_below "$STILLGLASS_STAGE_ROOT" "$stage_dir"
  mkdir -p -- "$stage_dir/usr/share/themes"

  "$source_dir/install.sh" \
    --dest "$stage_dir/usr/share/themes" \
    --name Stillglass \
    --color dark \
    --opacity normal \
    --nautilus stable
  write_manifest gtk "$stage_dir"
}

build_icons() {
  local source_dir
  local stage_dir="$STILLGLASS_STAGE_ROOT/icons-root"
  source_dir="$(component_source icons)"

  require_command gtk-update-icon-cache
  reset_below "$STILLGLASS_STAGE_ROOT" "$stage_dir"
  mkdir -p -- "$stage_dir/usr/share/icons"

  "$source_dir/install.sh" \
    --dest "$stage_dir/usr/share/icons" \
    --name Stillglass \
    --theme default \
    --folder-palette firewatch \
    --panel
  write_manifest icons "$stage_dir"
}

if (($# > 0)); then
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --list)
      list_components
      exit 0
      ;;
  esac
fi

if (($# == 0)); then
  requested_components=("${STILLGLASS_COMPONENTS[@]}")
else
  requested_components=("$@")
fi

for component in "${requested_components[@]}"; do
  is_component "$component" || die "unknown component: $component"
done

require_command git
require_command realpath
mkdir -p -- "$STILLGLASS_BUILD_ROOT" "$STILLGLASS_STAGE_ROOT"

for component in "${requested_components[@]}"; do
  printf 'Staging Stillglass %s...\n' "$component"
  "build_$component"
done

"$STILLGLASS_SCRIPT_DIR/verify-stage.sh" "${requested_components[@]}"
