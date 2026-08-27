#!/usr/bin/env bash

set -euo pipefail
umask 077

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_STATE_ROOT="${STILLGLASS_STATE_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/stillglass}"
STILLGLASS_SNAPSHOT_ROOT="$STILLGLASS_STATE_ROOT/snapshots"

usage() {
  cat <<'EOF'
Usage: scripts/snapshot-live.sh

Capture the package rollback artifacts and relevant GNOME settings before the
first Stillglass deployment. The snapshot is private user state, never Git data.
EOF
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

packages_are_installed_exactly() {
  local expected
  local installed

  for expected in "$@"; do
    installed="$(pacman -Qq "$expected" 2>/dev/null)" || return 1
    [[ "$installed" == "$expected" ]] || return 1
  done
}

record_setting() {
  local schema="$1"
  local key="$2"
  local output="$3"

  gsettings get "$schema" "$key" >"$output"
}

copy_cached_package() {
  local package_name="$1"
  local version
  local package_file

  version="$(pacman -Q "$package_name" | awk '{print $2}')"
  package_file="$(find /var/cache/pacman/pkg -maxdepth 1 -type f \
    -name "$package_name-$version-*.pkg.tar.*" ! -name '*.sig' \
    -print -quit)"
  [[ -n "$package_file" ]] || {
    die "cached rollback package is missing: $package_name $version"
  }

  cp -- "$package_file" "$snapshot_dir/packages/"
  if [[ -f "$package_file.sig" ]]; then
    cp -- "$package_file.sig" "$snapshot_dir/packages/"
  fi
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

for command in pacman gsettings dconf find; do
  command -v "$command" >/dev/null 2>&1 || die "required command is missing: $command"
done

packages_are_installed_exactly \
  gnome-shell nautilus libnautilus-extension || {
  die 'official Shell and Nautilus packages are required for a fresh snapshot'
}

snapshot_id="$(date '+%Y%m%dT%H%M%S%N%z')"
snapshot_dir="$STILLGLASS_SNAPSHOT_ROOT/$snapshot_id"
mkdir -p -m 0700 -- "$STILLGLASS_SNAPSHOT_ROOT"
mkdir -m 0700 -- "$snapshot_dir" "$snapshot_dir/gsettings" "$snapshot_dir/packages"

pacman -Q gnome-shell nautilus libnautilus-extension gnome-rounded-blur \
  >"$snapshot_dir/packages.txt"
copy_cached_package gnome-shell
copy_cached_package nautilus
copy_cached_package libnautilus-extension

record_setting org.gnome.shell enabled-extensions \
  "$snapshot_dir/gsettings/enabled-extensions"
record_setting org.gnome.shell disabled-extensions \
  "$snapshot_dir/gsettings/disabled-extensions"
record_setting org.gnome.desktop.interface gtk-theme \
  "$snapshot_dir/gsettings/gtk-theme"
record_setting org.gnome.desktop.interface icon-theme \
  "$snapshot_dir/gsettings/icon-theme"
record_setting org.gnome.desktop.interface color-scheme \
  "$snapshot_dir/gsettings/color-scheme"
record_setting org.gnome.desktop.interface cursor-theme \
  "$snapshot_dir/gsettings/cursor-theme"

if gsettings get org.gnome.shell.extensions.user-theme name \
  >"$snapshot_dir/gsettings/shell-theme" 2>/dev/null; then
  :
else
  rm -f -- "$snapshot_dir/gsettings/shell-theme"
fi

dconf dump /org/gnome/shell/ >"$snapshot_dir/dconf-shell.ini"
dconf dump /org/gnome/desktop/interface/ >"$snapshot_dir/dconf-interface.ini"

printf 'STILLGLASS_SNAPSHOT_VERSION=1\n' >"$snapshot_dir/snapshot-format"
ln -sfn -- "$snapshot_id" "$STILLGLASS_SNAPSHOT_ROOT/latest"
printf '%s\n' "$snapshot_dir"
