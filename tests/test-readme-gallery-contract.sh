#!/usr/bin/env bash
set -euo pipefail

readonly REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly CAPTURE_SCRIPT="${REPO_ROOT}/scripts/capture-readme-gallery.js"

require_literal() {
  local literal="$1"
  local description="$2"

  if ! grep -Fq -- "${literal}" "${CAPTURE_SCRIPT}"; then
    echo "FAIL: ${description}" >&2
    exit 1
  fi
}

require_literal 'const NAUTILUS_CAPTURE_WIDTH = 900;' \
  'Nautilus gallery window must remain wide enough for the sidebar'
require_literal "'/usr/bin/bwrap'" \
  'Nautilus gallery process must use a private mount namespace'
require_literal "const PRIVATE_MOUNT_ROOTS = ['/run/media', '/media', '/mnt'];" \
  'removable and user mount roots must be masked in the gallery namespace'
require_literal "'--tmpfs'" \
  'private mount roots must be covered inside the gallery namespace'
require_literal "launcher.setenv('XDG_CONFIG_HOME'" \
  'Nautilus must use synthetic gallery configuration'
require_literal "launcher.setenv('GVFS_REMOTE_VOLUME_MONITOR_IGNORE', '1', true);" \
  'Nautilus must not enumerate remote host volumes'
require_literal 'Gio.DBusError.UNIX_PROCESS_ID_UNKNOWN' \
  'gallery teardown must tolerate a vanished private service process'

if grep -Fq 'Clutter.KEY_F9' "${CAPTURE_SCRIPT}"; then
  echo 'FAIL: the gallery capture must not hide the Nautilus sidebar' >&2
  exit 1
fi

for image in files-and-icons.png overview-and-dock.png file-context-menu.png; do
  grep -Fq -- "${image}" "${CAPTURE_SCRIPT}"
  test -s "${REPO_ROOT}/assets/screenshots/${image}"
done

grep -Fq 'Files glass sidebar' "${REPO_ROOT}/README.md"
grep -Fq 'стеклянной боковой панелью Files' "${REPO_ROOT}/README.ru.md"

echo 'Stillglass README gallery contract is valid.'
