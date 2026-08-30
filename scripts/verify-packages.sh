#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_PACKAGE_ROOT="${STILLGLASS_PACKAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/packages/arch}"

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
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

require_package_file() {
  local package="$1"
  local path="$2"
  bsdtar -tf "$package" | grep -Fxq "$path" || {
    die "package $(basename -- "$package") is missing $path"
  }
}

require_metadata() {
  local package="$1"
  local line="$2"
  bsdtar -xOf "$package" .PKGINFO | grep -Fxq "$line" || {
    die "package $(basename -- "$package") is missing metadata: $line"
  }
}

mapfile -d '' packages < <(find "$STILLGLASS_PACKAGE_ROOT" -maxdepth 1 -type f \
  -name 'stillglass-*.pkg.tar.*' ! -name '*.sig' -print0)
[[ "${#packages[@]}" == 5 ]] || {
  die "expected 5 Stillglass packages, found ${#packages[@]}"
}

shell_package="$(package_for stillglass-shell)"
nautilus_package="$(package_for stillglass-nautilus)"
nautilus_library_package="$(package_for stillglass-libnautilus-extension)"
gtk_package="$(package_for stillglass-gtk-theme)"
icon_package="$(package_for stillglass-icon-theme)"

require_metadata "$shell_package" 'conflict = gnome-shell'
require_metadata "$shell_package" 'provides = gnome-shell=50.4'
require_metadata "$shell_package" 'depend = gnome-rounded-blur'
require_package_file "$shell_package" 'usr/bin/gnome-shell'
require_package_file "$shell_package" 'usr/share/stillglass/components/shell'

require_metadata "$nautilus_package" 'conflict = nautilus'
require_metadata "$nautilus_library_package" 'conflict = libnautilus-extension'
require_metadata "$nautilus_library_package" 'provides = libnautilus-extension.so=4-64'
require_package_file "$nautilus_package" 'usr/bin/nautilus'
require_package_file "$nautilus_library_package" 'usr/lib/libnautilus-extension.so.4.1'

require_package_file "$gtk_package" 'usr/share/themes/Stillglass-Dark/index.theme'
require_package_file "$icon_package" \
  'usr/share/icons/Stillglass-dark-panel/index.theme'
require_package_file "$icon_package" \
  'usr/share/icons/Stillglass-dark/places/scalable/folder.svg'
require_package_file "$icon_package" \
  'usr/share/icons/Stillglass-dark/places/scalable/folder-documents.svg'
bsdtar -xOf "$icon_package" \
  'usr/share/icons/Stillglass-dark/index.theme' | \
  grep -Fxq 'Name=Stillglass-dark' || {
  die 'icon package base theme does not expose the canonical name'
}
bsdtar -xOf "$icon_package" \
  'usr/share/icons/Stillglass-dark-panel/index.theme' | \
  grep -Fxq 'Name=Stillglass-dark-panel' || {
  die 'icon package panel overlay does not expose the canonical name'
}
icon_package_listing="$(bsdtar -tf "$icon_package")"
if grep -Eiq '^usr/share/icons/[^/]*(firewatch|adwaita)(/|$)' \
  <<<"$icon_package_listing"; then
  die 'icon package exposes a palette or upstream name in a theme directory'
fi

for package in "${packages[@]}"; do
  if bsdtar -tf "$package" | grep -Fq '.stillglass-component'; then
    die "internal staging manifest leaked into $(basename -- "$package")"
  fi
  pacman -Qip "$package" >/dev/null
done

printf 'Stillglass Arch packages are valid.\n'
