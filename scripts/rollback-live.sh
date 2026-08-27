#!/usr/bin/env bash

set -euo pipefail
umask 077

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_STATE_ROOT="${STILLGLASS_STATE_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/stillglass}"
STILLGLASS_SNAPSHOT_ROOT="$STILLGLASS_STATE_ROOT/snapshots"

usage() {
  cat <<'EOF'
Usage: scripts/rollback-live.sh --apply [SNAPSHOT]

Restore the official Shell, Nautilus and libnautilus-extension packages from a
private Stillglass snapshot, remove Stillglass theme packages, and restore the
captured GNOME settings. SNAPSHOT defaults to the active deployment snapshot.
EOF
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

restore_setting() {
  local schema="$1"
  local key="$2"
  local input="$3"
  local value

  [[ -f "$input" ]] || die "snapshot setting is missing: $input"
  value="$(<"$input")"
  gsettings set "$schema" "$key" "$value"
}

if (($# < 1 || $# > 2)) || [[ "$1" != --apply ]]; then
  usage
  exit 2
fi

for command in pacman pkexec gsettings realpath find; do
  command -v "$command" >/dev/null 2>&1 || die "required command is missing: $command"
done

if (($# == 2)); then
  snapshot_dir="$2"
elif [[ -f "$STILLGLASS_STATE_ROOT/active-snapshot" ]]; then
  snapshot_dir="$(<"$STILLGLASS_STATE_ROOT/active-snapshot")"
else
  die 'no active Stillglass snapshot was recorded'
fi

snapshot_root="$(realpath -m -- "$STILLGLASS_SNAPSHOT_ROOT")"
snapshot_dir="$(realpath -m -- "$snapshot_dir")"
[[ "$snapshot_root" != / && "$snapshot_dir" == "$snapshot_root/"* ]] || {
  die "snapshot is outside the Stillglass state root: $snapshot_dir"
}
[[ -f "$snapshot_dir/snapshot-format" ]] || die 'invalid Stillglass snapshot'

mapfile -d '' rollback_packages < <(find "$snapshot_dir/packages" -maxdepth 1 \
  -type f -name '*.pkg.tar.*' ! -name '*.sig' -print0)
[[ "${#rollback_packages[@]}" == 3 ]] || {
  die "expected 3 official rollback packages, found ${#rollback_packages[@]}"
}

pkexec pacman -U --ask=4 --noconfirm "${rollback_packages[@]}"

stillglass_data_packages=()
for package in stillglass-gtk-theme stillglass-icon-theme; do
  if pacman -Q "$package" >/dev/null 2>&1; then
    stillglass_data_packages+=("$package")
  fi
done
if ((${#stillglass_data_packages[@]} > 0)); then
  pkexec pacman -R --noconfirm "${stillglass_data_packages[@]}"
fi

restore_setting org.gnome.shell enabled-extensions \
  "$snapshot_dir/gsettings/enabled-extensions"
restore_setting org.gnome.shell disabled-extensions \
  "$snapshot_dir/gsettings/disabled-extensions"
restore_setting org.gnome.desktop.interface gtk-theme \
  "$snapshot_dir/gsettings/gtk-theme"
restore_setting org.gnome.desktop.interface icon-theme \
  "$snapshot_dir/gsettings/icon-theme"
restore_setting org.gnome.desktop.interface color-scheme \
  "$snapshot_dir/gsettings/color-scheme"
restore_setting org.gnome.desktop.interface cursor-theme \
  "$snapshot_dir/gsettings/cursor-theme"

if [[ -f "$snapshot_dir/gsettings/shell-theme" ]]; then
  restore_setting org.gnome.shell.extensions.user-theme name \
    "$snapshot_dir/gsettings/shell-theme"
fi

printf '%s\n' "$snapshot_dir" >"$STILLGLASS_STATE_ROOT/last-rollback"
printf 'Stillglass rollback applied. Log out and back in to load the official Shell.\n'
