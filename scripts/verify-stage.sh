#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_STAGE_ROOT="${STILLGLASS_STAGE_ROOT:-$STILLGLASS_REPO_ROOT/dist/stage}"

# shellcheck source=../config/components.lock
source "$STILLGLASS_REPO_ROOT/config/components.lock"

readonly STILLGLASS_COMPONENTS=(shell nautilus gtk icons)

usage() {
  cat <<'EOF'
Usage: scripts/verify-stage.sh [COMPONENT ...]

Verify staged Stillglass component trees without modifying the live desktop.
With no component arguments, all components are verified.
EOF
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

require_file() {
  [[ -f "$1" ]] || die "required staged file is missing: $1"
}

require_executable() {
  [[ -x "$1" ]] || die "required staged executable is missing: $1"
}

assert_no_broken_links() {
  local root="$1"
  local broken
  broken="$(find -L "$root" -type l -print -quit)"
  [[ -z "$broken" ]] || die "broken staged symlink: $broken"
}

expected_revision() {
  case "$1" in
    shell) printf '%s\n' "$STILLGLASS_SHELL_REV" ;;
    nautilus) printf '%s\n' "$STILLGLASS_NAUTILUS_REV" ;;
    gtk) printf '%s\n' "$STILLGLASS_GTK_REV" ;;
    icons) printf '%s\n' "$STILLGLASS_ICONS_REV" ;;
    *) die "unknown component: $1" ;;
  esac
}

stage_directory() {
  case "$1" in
    shell) printf '%s/shell-root\n' "$STILLGLASS_STAGE_ROOT" ;;
    nautilus) printf '%s/nautilus-root\n' "$STILLGLASS_STAGE_ROOT" ;;
    gtk) printf '%s/gtk-root\n' "$STILLGLASS_STAGE_ROOT" ;;
    icons) printf '%s/icons-root\n' "$STILLGLASS_STAGE_ROOT" ;;
    *) die "unknown component: $1" ;;
  esac
}

verify_manifest() {
  local component="$1"
  local stage_dir="$2"
  local manifest="$stage_dir/.stillglass-component"
  local revision

  revision="$(expected_revision "$component")"
  require_file "$manifest"
  grep -Fxq "STILLGLASS_COMPONENT=$component" "$manifest" || {
    die "invalid component manifest: $manifest"
  }
  grep -Fxq "STILLGLASS_REVISION=$revision" "$manifest" || {
    die "staged $component does not match its locked revision"
  }
}

verify_shell() {
  local stage_dir
  stage_dir="$(stage_directory shell)"

  require_executable "$stage_dir/usr/bin/gnome-shell"
  require_file "$stage_dir/usr/lib/gnome-shell-stillglass-locations-worker.js"
  require_file "$stage_dir/usr/share/gnome-shell/gnome-shell-theme.gresource"
  require_file "$stage_dir/usr/share/glib-2.0/schemas/org.gnome.shell.stillglass.dock.gschema.xml"
  require_file "$stage_dir/usr/share/glib-2.0/schemas/00_org.gnome.shell.stillglass.dock.gschema.override"
  verify_manifest shell "$stage_dir"
  assert_no_broken_links "$stage_dir"
}

verify_nautilus() {
  local stage_dir
  local schema
  local default_zoom
  stage_dir="$(stage_directory nautilus)"
  schema="$stage_dir/usr/share/glib-2.0/schemas/org.gnome.nautilus.gschema.xml"

  require_executable "$stage_dir/usr/bin/nautilus"
  require_file "$stage_dir/usr/lib/libnautilus-extension.so.4.1"
  require_file "$stage_dir/usr/share/applications/org.gnome.Nautilus.desktop"
  require_file "$schema"
  default_zoom="$(xmllint --xpath \
    "string(//schema[@id='org.gnome.nautilus.icon-view']/key[@name='default-zoom-level']/default)" \
    "$schema")"
  [[ "$default_zoom" == "'small-plus'" ]] || {
    die "staged Nautilus default grid zoom is $default_zoom, expected 'small-plus'"
  }
  grep -aFq 'nautilus-context-menu' "$stage_dir/usr/bin/nautilus" || {
    die 'staged Nautilus does not contain the context-menu style marker'
  }
  verify_manifest nautilus "$stage_dir"
  assert_no_broken_links "$stage_dir"
}

verify_gtk() {
  local stage_dir
  local theme_dir
  local gtk4_css
  stage_dir="$(stage_directory gtk)"
  theme_dir="$stage_dir/usr/share/themes/Stillglass-Dark"
  gtk4_css="$theme_dir/gtk-4.0/gtk.css"

  require_file "$theme_dir/index.theme"
  require_file "$theme_dir/gtk-3.0/gtk.css"
  require_file "$gtk4_css"
  grep -Fq 'Stillglass' "$theme_dir/index.theme" || {
    die "theme metadata is not branded Stillglass: $theme_dir/index.theme"
  }
  for declaration in \
    'popover.menu.nautilus-context-menu {' \
    'font-family: "Adwaita Sans";' \
    'font-size: 11pt;' \
    'background-color: rgba(18, 19, 22, 0.58);' \
    'min-width: 208px;' \
    'padding: 6px;' \
    'min-height: 19px;' \
    'padding: 9px 12px;' \
    'border-radius: 12px;' \
    'margin-left: 6px;' \
    'background-color: rgba(255, 255, 255, 0.14);'; do
    grep -Fq "$declaration" "$gtk4_css" || {
      die "staged GTK context-menu contract is missing: $declaration"
    }
  done
  verify_manifest gtk "$stage_dir"
  assert_no_broken_links "$stage_dir"
}

verify_icons() {
  local stage_dir
  local icon_root
  local base_theme
  local overlay_theme
  local folder_name
  local folder_path
  local resolved_folder
  local svg
  local svg_count=0
  local cache_count
  local actual_themes
  local expected_themes
  stage_dir="$(stage_directory icons)"
  icon_root="$stage_dir/usr/share/icons"
  base_theme="$icon_root/Stillglass-dark"
  overlay_theme="$icon_root/Stillglass-dark-panel"

  expected_themes=$'Stillglass\nStillglass-dark\nStillglass-dark-panel\nStillglass-light\nStillglass-light-panel\nStillglass-panel'
  actual_themes="$(find "$icon_root" -mindepth 1 -maxdepth 1 -type d \
    -printf '%f\n' | sort)"
  [[ "$actual_themes" == "$expected_themes" ]] || {
    die "unexpected staged icon themes: $actual_themes"
  }

  require_file "$base_theme/index.theme"
  require_file "$overlay_theme/index.theme"
  grep -Fxq 'Name=Stillglass-dark' "$base_theme/index.theme" || {
    die 'base icon theme does not expose the canonical Stillglass-dark name'
  }
  grep -Fxq 'Name=Stillglass-dark-panel' "$overlay_theme/index.theme" || {
    die 'panel overlay does not expose the canonical Stillglass-dark-panel name'
  }
  grep -Fxq 'Inherits=Stillglass-dark,hicolor' \
    "$overlay_theme/index.theme" || {
    die 'panel overlay does not inherit the Stillglass-dark base theme'
  }
  if find "$icon_root" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' |
    grep -Eiq '(firewatch|adwaita)'; then
    die 'staged icon theme directory exposes a palette or upstream name'
  fi
  if grep -Eih '^Name=.*(firewatch|adwaita)' "$icon_root"/*/index.theme |
    grep -q .; then
    die 'staged icon theme metadata exposes a palette or upstream name'
  fi
  for folder_name in folder folder-documents folder-downloads folder-music \
    folder-pictures folder-videos; do
    folder_path="$base_theme/places/scalable/$folder_name.svg"
    require_file "$folder_path"
    resolved_folder="$(realpath -- "$folder_path")"
    [[ "$resolved_folder" == "$base_theme/"* ]] || {
      die "Stillglass folder resolves outside its theme: $folder_path"
    }
    xmllint --noout "$resolved_folder"
    for color in '#F1A461' '#F7B36D' '#E16F33'; do
      grep -Fq "$color" "$resolved_folder" || {
        die "$folder_name is missing Stillglass color $color"
      }
    done
  done
  require_file "$base_theme/status/symbolic/stillglass-qbittorrent-tray-symbolic.svg"
  cache_count="$(find "$icon_root" -name icon-theme.cache -type f | wc -l)"
  [[ "$cache_count" == 6 ]] || die "expected 6 icon caches, found $cache_count"

  while IFS= read -r -d '' svg; do
    xmllint --noout "$svg"
    ((svg_count += 1))
  done < <(find "$base_theme/status/symbolic" \
    -name 'stillglass-*-tray-symbolic.svg' -type f -print0)
  [[ "$svg_count" == 6 ]] || die "expected 6 Stillglass tray glyphs, found $svg_count"

  verify_manifest icons "$stage_dir"
  assert_no_broken_links "$stage_dir"
}

if (($# > 0)) && [[ "$1" == -h || "$1" == --help ]]; then
  usage
  exit 0
fi

if (($# == 0)); then
  requested_components=("${STILLGLASS_COMPONENTS[@]}")
else
  requested_components=("$@")
fi

for component in "${requested_components[@]}"; do
  case "$component" in
    shell|nautilus|gtk|icons) ;;
    *) die "unknown component: $component" ;;
  esac

  "verify_$component"
  printf 'PASS: staged %s\n' "$component"
done

printf 'Stillglass staged output is valid.\n'
