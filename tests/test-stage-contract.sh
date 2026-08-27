#!/usr/bin/env bash

set -euo pipefail

STILLGLASS_TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STILLGLASS_REPO_ROOT="$(cd -- "$STILLGLASS_TEST_DIR/.." && pwd)"

bash -n "$STILLGLASS_REPO_ROOT/scripts/stage.sh"
bash -n "$STILLGLASS_REPO_ROOT/scripts/verify-stage.sh"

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

