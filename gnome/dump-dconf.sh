#!/usr/bin/env bash
#
# Regenerate gnome/dconf/*.ini and gnome/extensions.txt from the current
# GNOME session. Secret-looking keys (tokens, passwords, API keys) are stripped.
#
set -euo pipefail

GNOME_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${GNOME_DIR}/dconf"

PATHS=(
  "desktop/background"
  "desktop/interface"
  "desktop/peripherals"
  "desktop/wm/keybindings"
  "desktop/wm/preferences"
  "mutter"
  "settings-daemon/plugins/media-keys"
  "shell"
)

mkdir -p "$OUT_DIR"

for path in "${PATHS[@]}"; do
  name="${path//\//__}"
  dconf dump "/org/gnome/${path}/" \
    | grep -vEi '^[[:space:]]*[[:alnum:]_-]*(token|secret|password|passwd|api[-_]?key)[[:alnum:]_-]*=' \
    > "${OUT_DIR}/${name}.ini" || true
done

gnome-extensions list --enabled > "${GNOME_DIR}/extensions.txt"

echo "Updated ${OUT_DIR} and ${GNOME_DIR}/extensions.txt"
