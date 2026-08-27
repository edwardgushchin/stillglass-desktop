#!/usr/bin/env bash

set -euo pipefail
umask 077

STILLGLASS_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_SCRIPT_DIR/.." && pwd)"
STILLGLASS_STATE_ROOT="${STILLGLASS_STATE_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/stillglass}"
STILLGLASS_SCREENSHOT_HELPER="${STILLGLASS_SCREENSHOT_HELPER:-$HOME/.local/bin/codex-screenshot}"
STILLGLASS_SCREENSHOT_PATCH="$STILLGLASS_REPO_ROOT/integrations/codex-screenshot-stillglass.patch"
STILLGLASS_SCREENSHOT_BASE_SHA256=01c63da1dcf9b6d7a1b43ce3c88c31063bc140bb269fc8156fcb21b9910f3e4c

usage() {
  cat <<'EOF'
Usage: scripts/install-screenshot-guard.sh --apply

Teach the guarded Codex screenshot helper to recognize a running native
Stillglass Shell. The original helper is backed up in private Stillglass state.
EOF
}

die() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

if (($# != 1)) || [[ "$1" != --apply ]]; then
  usage
  exit 2
fi

for command in patch sha256sum gjs; do
  command -v "$command" >/dev/null 2>&1 || die "required command is missing: $command"
done

[[ -f "$STILLGLASS_SCREENSHOT_HELPER" ]] || {
  die "screenshot helper is missing: $STILLGLASS_SCREENSHOT_HELPER"
}

if grep -Fq 'STILLGLASS_SHELL_MARKER' "$STILLGLASS_SCREENSHOT_HELPER"; then
  printf 'Stillglass screenshot guard is already installed.\n'
  exit 0
fi

actual_sha256="$(sha256sum "$STILLGLASS_SCREENSHOT_HELPER" | awk '{print $1}')"
[[ "$actual_sha256" == "$STILLGLASS_SCREENSHOT_BASE_SHA256" ]] || {
  die 'screenshot helper changed; refusing to apply an unreviewed patch'
}

backup_dir="$STILLGLASS_STATE_ROOT/integrations/$(date '+%Y%m%dT%H%M%S%N%z')"
mkdir -p -m 0700 -- "$backup_dir"
cp -p -- "$STILLGLASS_SCREENSHOT_HELPER" "$backup_dir/codex-screenshot"

patch --silent --forward "$STILLGLASS_SCREENSHOT_HELPER" \
  <"$STILLGLASS_SCREENSHOT_PATCH"
chmod 0755 "$STILLGLASS_SCREENSHOT_HELPER"
gjs "$STILLGLASS_SCREENSHOT_HELPER" --help >/dev/null

printf 'Stillglass screenshot guard installed. Backup: %s\n' "$backup_dir"

