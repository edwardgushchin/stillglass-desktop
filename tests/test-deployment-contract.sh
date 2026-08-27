#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"

for script in snapshot-live.sh install-live.sh rollback-live.sh live-status.sh; do
  bash -n "$STILLGLASS_REPO_ROOT/scripts/$script"
done

"$STILLGLASS_REPO_ROOT/scripts/snapshot-live.sh" --help >/dev/null
"$STILLGLASS_REPO_ROOT/scripts/install-live.sh" --help >/dev/null 2>&1 || {
  [[ "$?" == 2 ]]
}
"$STILLGLASS_REPO_ROOT/scripts/rollback-live.sh" --help >/dev/null 2>&1 || {
  [[ "$?" == 2 ]]
}

extension_count="$(grep -cv '^[[:space:]]*$' \
  "$STILLGLASS_REPO_ROOT/config/ported-extensions.list")"
[[ "$extension_count" == 9 ]] || {
  printf 'FAIL: expected 9 ported extension UUIDs, found %s\n' \
    "$extension_count" >&2
  exit 1
}

grep -Fq 'pkexec pacman -U --ask=4 --noconfirm' \
  "$STILLGLASS_REPO_ROOT/scripts/install-live.sh"
grep -Fq 'pkexec pacman -U --ask=4 --noconfirm' \
  "$STILLGLASS_REPO_ROOT/scripts/rollback-live.sh"

if grep -Eq '(^|[[:space:]])sudo([[:space:]]|$)' \
  "$STILLGLASS_REPO_ROOT/scripts/"*-live.sh; then
  printf 'FAIL: deployment scripts must not use sudo\n' >&2
  exit 1
fi

printf 'Stillglass deployment contract is valid.\n'
