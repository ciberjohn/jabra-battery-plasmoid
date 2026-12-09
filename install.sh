#!/usr/bin/env bash
# Installs or upgrades the Jabra Headset Battery plasmoid for the current user.
# No root needed: the package goes to ~/.local/share/plasma/plasmoids/.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
  echo "ERROR: kpackagetool6 not found - this widget needs KDE Plasma 6." >&2
  exit 1
fi
if ! command -v jabridge >/dev/null 2>&1; then
  echo "WARNING: 'jabridge' is not on PATH - the widget will not show any level."
  echo "         Get it from https://github.com/Watchdog0x/jabridge first."
fi

if kpackagetool6 --type Plasma/Applet --upgrade "$SRC" 2>/dev/null; then
  echo "plasmoid upgraded: com.ciberjohn.jabrabattery"
else
  kpackagetool6 --type Plasma/Applet --install "$SRC"
  echo "plasmoid installed: com.ciberjohn.jabrabattery"
fi

kbuildsycoca6 >/dev/null 2>&1 || true

# plasmashell may serve stale compiled QML from its cache after an upgrade;
# clear it and restart the shell so the new code actually loads.
if systemctl --user is-active --quiet plasma-plasmashell.service 2>/dev/null; then
  rm -rf "$HOME/.cache/plasmashell/qmlcache"
  systemctl --user restart plasma-plasmashell.service
  echo "plasmashell restarted (QML cache cleared so the upgrade takes effect)"
fi

cat <<'EOF'

Done. Add the widget once:
  - Panel:   right-click the panel -> Add Widgets -> "Jabra Headset Battery"
  - Desktop: right-click the desktop -> Add Widgets -> "Jabra Headset Battery"

Requirements and troubleshooting: see README.md
EOF
