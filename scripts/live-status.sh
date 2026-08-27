#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_STATE_ROOT="${STILLGLASS_STATE_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/stillglass}"

for package in \
  gnome-shell nautilus libnautilus-extension \
  stillglass-shell stillglass-nautilus stillglass-libnautilus-extension \
  stillglass-gtk-theme stillglass-icon-theme gnome-rounded-blur; do
  pacman -Q "$package" 2>/dev/null || true
done

printf 'gtk-theme: %s\n' \
  "$(gsettings get org.gnome.desktop.interface gtk-theme)"
printf 'icon-theme: %s\n' \
  "$(gsettings get org.gnome.desktop.interface icon-theme)"
printf 'enabled-extensions: %s\n' \
  "$(gsettings get org.gnome.shell enabled-extensions)"

if [[ -f "$STILLGLASS_STATE_ROOT/active-snapshot" ]]; then
  printf 'rollback-snapshot: %s\n' \
    "$(<"$STILLGLASS_STATE_ROOT/active-snapshot")"
else
  printf 'rollback-snapshot: none\n'
fi

if [[ -d /usr/share/stillglass/components ]]; then
  find /usr/share/stillglass/components -maxdepth 1 -type f \
    -printf 'component: %f ' -exec cat {} \;
fi

