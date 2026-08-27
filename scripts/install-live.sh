#!/usr/bin/env bash

set -euo pipefail
umask 077

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_PACKAGE_ROOT="${STILLGLASS_PACKAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/packages/arch}"
STILLGLASS_STATE_ROOT="${STILLGLASS_STATE_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/stillglass}"
STILLGLASS_PORTED_EXTENSIONS="$STILLGLASS_REPO_ROOT/config/ported-extensions.list"

usage() {
  cat <<'EOF'
Usage: scripts/install-live.sh --apply

Install verified Stillglass pacman packages, select the Stillglass GTK and icon
themes, and remove only source-ported extensions from the enabled list.

The running Shell is not restarted. Log out and back in after this command,
then perform visual QA before treating the deployment as accepted.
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

package_for() {
  local expected_name="$1"
  local package
  local package_name

  while IFS= read -r -d '' package; do
    package_name="$(pacman -Qp "$package" | awk '{print $1}')"
    if [[ "$package_name" == "$expected_name" ]]; then
      printf '%s\n' "$package"
      return 0
    fi
  done < <(find "$STILLGLASS_PACKAGE_ROOT" -maxdepth 1 -type f \
    -name 'stillglass-*.pkg.tar.*' ! -name '*.sig' -print0)

  die "package is missing: $expected_name"
}

filter_ported_extensions() {
  local current
  current="$(gsettings get org.gnome.shell enabled-extensions)"

  python3 -c '
import ast
import pathlib
import sys

current = sys.argv[1]
if current.startswith("@as "):
    current = current[4:]
enabled = ast.literal_eval(current)
ported = {
    line.strip()
    for line in pathlib.Path(sys.argv[2]).read_text().splitlines()
    if line.strip() and not line.lstrip().startswith("#")
}
print(repr([uuid for uuid in enabled if uuid not in ported]))
' "$current" "$STILLGLASS_PORTED_EXTENSIONS"
}

if (($# != 1)) || [[ "$1" != --apply ]]; then
  usage
  exit 2
fi

for command in pacman pkexec gsettings python3 find; do
  command -v "$command" >/dev/null 2>&1 || die "required command is missing: $command"
done

pacman -Q gnome-rounded-blur >/dev/null || {
  die 'gnome-rounded-blur is required by the accepted Stillglass glass profile'
}

"$STILLGLASS_SCRIPT_DIR/verify-packages.sh"

if packages_are_installed_exactly \
  gnome-shell nautilus libnautilus-extension; then
  snapshot_dir="$($STILLGLASS_SCRIPT_DIR/snapshot-live.sh)"
elif packages_are_installed_exactly stillglass-shell stillglass-nautilus \
  stillglass-libnautilus-extension && \
  [[ -f "$STILLGLASS_STATE_ROOT/active-snapshot" ]]; then
  snapshot_dir="$(<"$STILLGLASS_STATE_ROOT/active-snapshot")"
else
  die 'package state is mixed and cannot be deployed safely'
fi

packages=(
  "$(package_for stillglass-gtk-theme)"
  "$(package_for stillglass-icon-theme)"
  "$(package_for stillglass-libnautilus-extension)"
  "$(package_for stillglass-nautilus)"
  "$(package_for stillglass-shell)"
)

"$STILLGLASS_SCRIPT_DIR/install-screenshot-guard.sh" --apply
pkexec pacman -U --ask=4 --noconfirm "${packages[@]}"

filtered_extensions="$(filter_ported_extensions)"
gsettings set org.gnome.shell enabled-extensions "$filtered_extensions"
gsettings set org.gnome.desktop.interface gtk-theme 'Stillglass-Dark'
gsettings set org.gnome.desktop.interface icon-theme \
  'Stillglass-firewatch-dark-Adwaita-panel'

mkdir -p -m 0700 -- "$STILLGLASS_STATE_ROOT"
printf '%s\n' "$snapshot_dir" >"$STILLGLASS_STATE_ROOT/active-snapshot"
pacman -Q stillglass-shell stillglass-nautilus \
  stillglass-libnautilus-extension stillglass-gtk-theme stillglass-icon-theme \
  >"$STILLGLASS_STATE_ROOT/installed-packages"

printf 'Stillglass packages installed. Log out and back in before visual QA.\n'
printf 'Rollback snapshot: %s\n' "$snapshot_dir"
