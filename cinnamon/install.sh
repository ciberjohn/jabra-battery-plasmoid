#!/usr/bin/env bash
# Installs or upgrades the Jabra Headset Battery Cinnamon applet for the
# current user. No root needed: the package goes to
# ~/.local/share/cinnamon/applets/.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
APPLET_DIR="$SRC/jabra-battery@ciberjohn"
UUID="jabra-battery@ciberjohn"
DEST="$HOME/.local/share/cinnamon/applets/$UUID"

if [ ! -d "$APPLET_DIR" ]; then
  echo "ERROR: $APPLET_DIR not found - run this script from the repository's cinnamon/ directory." >&2
  exit 1
fi
if ! command -v cinnamon >/dev/null 2>&1; then
  echo "ERROR: 'cinnamon' not found - this applet needs the Linux Mint Cinnamon desktop." >&2
  exit 1
fi
if ! command -v jabridge >/dev/null 2>&1; then
  echo "WARNING: 'jabridge' is not on PATH - the applet will not show any level."
  echo "         Get it from https://github.com/Watchdog0x/jabridge first."
fi

mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST"          # upgrades: replace the previous copy wholesale
cp -r "$APPLET_DIR" "$DEST"
echo "applet installed: $UUID"

cat <<'EOF'

Done. Restart Cinnamon so the applet code is picked up (Ctrl+Alt+Esc restarts
it in place), then add the applet once:
  - Menu -> (System Settings ->) Applets -> Manage -> "Jabra Headset Battery"
    -> add it to the panel
  - or right-click the panel -> Applets -> "Jabra Headset Battery"

Requirements and troubleshooting: see README.md (section "Linux Mint / Cinnamon applet").
EOF
