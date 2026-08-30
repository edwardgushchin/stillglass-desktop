#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"
STILLGLASS_WORKSPACE_ROOT="$(cd -- "$STILLGLASS_REPO_ROOT/.." && pwd)"
STILLGLASS_F5_RUNNER="$STILLGLASS_WORKSPACE_ROOT/.vscode/run-stillglass-shell.mjs"

bash -n "$STILLGLASS_REPO_ROOT/scripts/stage.sh"
bash -n "$STILLGLASS_REPO_ROOT/scripts/verify-stage.sh"
bash -n "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"
node --check "$STILLGLASS_F5_RUNNER"

grep -Fq 'readonly STILLGLASS_MIN_FAKEROOT_VERSION=2.1' \
  "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"
grep -Fq 'STILLGLASS_FAKEROOT_PATH' \
  "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"
grep -Fq 'options for fakeroot: --port' \
  "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"
grep -Fq 'FAKEROOTDONTTRYCHOWN=1 \' \
  "$STILLGLASS_REPO_ROOT/scripts/package-arch.sh"

grep -Fq "const stillglassIconTheme =" "$STILLGLASS_F5_RUNNER"
grep -Fq "'Stillglass-dark-panel'" "$STILLGLASS_F5_RUNNER"
grep -Fq "const defaultGridZoom = 'small-plus';" "$STILLGLASS_F5_RUNNER"
grep -Fq "path.join(configDir, 'gtk-4.0')" "$STILLGLASS_F5_RUNNER"
grep -Fq 'gtk-icon-theme-name=${stillglassIconTheme}' "$STILLGLASS_F5_RUNNER"
grep -Fq "'org.gnome.nautilus.icon-view', 'default-zoom-level'," \
  "$STILLGLASS_F5_RUNNER"
grep -Fq "'org.gnome.desktop.search-providers', 'disable-external', 'true'" \
  "$STILLGLASS_F5_RUNNER"
grep -Fq "shellArgs.push('--headless', '--virtual-monitor=1280x800');" \
  "$STILLGLASS_F5_RUNNER"
grep -Fq "args.includes('--devkit')" \
  "$STILLGLASS_WORKSPACE_ROOT/.vscode/stillglass-f5-session.mjs"
grep -Fq 'org.freedesktop.systemd1.Manager.Subscribe' \
  "$STILLGLASS_WORKSPACE_ROOT/.vscode/stillglass-f5-session.mjs"
if grep -Fq 'gtk-application-prefer-dark-theme' "$STILLGLASS_F5_RUNNER"; then
  printf 'FAIL: F5 must use color-scheme instead of unsupported libadwaita GTK setting\n' >&2
  exit 1
fi

grep -Fq -- '--folder-palette firewatch' \
  "$STILLGLASS_REPO_ROOT/scripts/stage.sh"
grep -Fq -- '--panel' "$STILLGLASS_REPO_ROOT/scripts/stage.sh"
if grep -Fq -- '--theme firewatch' "$STILLGLASS_REPO_ROOT/scripts/stage.sh"; then
  printf 'FAIL: folder palette must not be encoded in the public theme name\n' >&2
  exit 1
fi

expected_components=$'shell\nnautilus\ngtk\nicons'
actual_components="$($STILLGLASS_REPO_ROOT/scripts/stage.sh --list)"
[[ "$actual_components" == "$expected_components" ]] || {
  printf 'FAIL: unexpected staged component list\n' >&2
  exit 1
}

if "$STILLGLASS_REPO_ROOT/scripts/stage.sh" invalid-component >/dev/null 2>&1; then
  printf 'FAIL: stage.sh accepted an invalid component\n' >&2
  exit 1
fi

if grep -Eq '(^|[[:space:]])(sudo|pkexec)([[:space:]]|$)' \
  "$STILLGLASS_REPO_ROOT/scripts/stage.sh"; then
  printf 'FAIL: staged builds must not escalate privileges\n' >&2
  exit 1
fi

printf 'Stillglass staging contract is valid.\n'
