# Jabra Headset Battery — Plasma 6 & Linux Mint (Cinnamon) widgets

<p align="center">
  <img src="jabra-widget.png" alt="Jabra Headset Battery widget in a Plasma panel">
</p>

<p align="center">
  <b>Always-visible battery percentage for your Jabra headset — right in your KDE panel or your Linux Mint panel.</b>
  <br/>
  <em>Built for Plasma 6 · ported to Linux Mint (Cinnamon) · works with any <a href="https://github.com/Watchdog0x/jabridge">jabridge</a>-supported headset behind a Link&nbsp;370/380 USB dongle</em>
</p>

---

## Why this exists

Jabra headsets paired through their USB dongle (Link 370 / Link 380) look like a plain
USB audio device to Linux: **no battery is exposed to `upower` or `bluetoothd`**, so
the desktop's built-in battery widget simply never shows one. The only tool that
knows the level is [`jabridge`](https://github.com/Watchdog0x/jabridge) — and it runs on
the command line, not in your panel.

These widgets bridge that gap: they poll `jabridge battery` every 60 seconds and render
the level like a first-class battery widget.

## Features

- 🎧 **Panel (compact):** headset icon + live percentage, tooltip with model and status
- 🖥 **Desktop (full):** model name, big percentage, jabridge status line, update time, Refresh button *(see [Known issues](#known-issues))* — Plasma only
- 🔋 **Color-coded:** orange below 40%, red below 20%
- 📴 **Graceful:** shows an en dash and the jabridge status when the headset is off or away
- ⚡ **Cheap:** one CLI poll per minute — no daemon of its own
- 🔁 **Model-agnostic:** the headset name is parsed from the jabridge output, not hardcoded

## Requirements (Plasma widget)

| What | Why |
|---|---|
| **KDE Plasma 6.x** (tested on 6.6, Wayland) | The widget uses the Plasma 6 QML API — Plasma 5 is *not* supported |
| **`org.kde.plasma.plasma5support` QML module** | Ships with Plasma 6 workspaces (on Debian/Ubuntu: part of the `libplasma5support` / `plasma-workspace` packages) |
| **[jabridge](https://github.com/Watchdog0x/jabridge)** installed and on `PATH` | The only source of the battery level; run `jabridge battery` once and check it prints e.g. `Jabra Evolve2 65: 77%` |
| **Jabra headset + Link 370/380 dongle** (or however your jabridge reaches the headset) | Tested with an Evolve2 65 over a Link 370 |

## Install (Plasma)

```bash
git clone https://github.com/ciberjohn/jabra-battery-plasmoid.git
cd jabra-battery-plasmoid
./install.sh
```

Then add it once (the installer prints this too):

- **Panel:** right-click the panel → *Add Widgets* → **Jabra Headset Battery**
- **Desktop:** right-click the desktop → *Add Widgets* → **Jabra Headset Battery**

Manual alternative, if you prefer:

```bash
kpackagetool6 --type Plasma/Applet --install /path/to/jabra-battery-plasmoid
kbuildsycoca6
```

## How it works (Plasma)

The plasmoid connects Plasma's `plasma5support` *executable* data engine to the source
string `jabridge battery`, parses `Model: NN%` from its stdout, and re-renders. When the
output does not match (e.g. `No headset connected`), it shows the status text instead of
a number. That's the whole thing — no background service of its own, nothing running as
root.

## Customization (Plasma)

Both knobs are at the top of [`contents/ui/main.qml`](contents/ui/main.qml):

- **Poll interval** — `Timer { interval: 60000 ... }` (milliseconds)
- **Color thresholds** — in `batteryColor()`: `< 20` red, `< 40` orange

After editing, re-run `./install.sh`.

## Linux Mint (Cinnamon) applet

The same widget for Linux Mint's default desktop lives in [`cinnamon/`](cinnamon/):
a Cinnamon panel applet (`jabra-battery@ciberjohn`) with the same behavior — it polls
`jabridge battery` every 60 seconds, parses `Model: NN%`, and shows a headset icon +
live percentage in the panel (orange below 40%, red below 20%). Left-click opens a menu
with the model name, percentage, jabridge status line, update time and a Refresh item.

Requires **Linux Mint 21+** (Cinnamon 5.4+) and
[jabridge](https://github.com/Watchdog0x/jabridge) on `PATH`.

```bash
git clone https://github.com/ciberjohn/jabra-battery-plasmoid.git
cd jabra-battery-plasmoid/cinnamon
./install.sh
```

Then restart Cinnamon (**Ctrl+Alt+Esc** restarts it in place) and add the applet once:
**System Settings → Applets → Manage → Jabra Headset Battery** (or right-click the
panel → *Applets*).

Manual alternative: copy `cinnamon/jabra-battery@ciberjohn/` to
`~/.local/share/cinnamon/applets/` and restart Cinnamon.

Both knobs are at the top of [`cinnamon/jabra-battery@ciberjohn/applet.js`](cinnamon/jabra-battery@ciberjohn/applet.js):

- **Poll interval** — `POLL_INTERVAL_SECONDS`
- **Icon** — `ICON_NAME` (`audio-headphones`; Mint-Y, Mint's default icon theme, has no `audio-headset`)

## Troubleshooting

**The widget shows `–` forever** — run `jabridge battery` in a terminal. If that prints
no percentage, fix jabridge/dongle first; the widget can only show what it gets. If
jabridge is installed but not on the session's `PATH`, link it into `~/.local/bin`.

**You upgraded but see an old version / an old error** — plasmashell caches compiled QML
in `~/.cache/plasmashell/qmlcache`. The installer clears it, but if you installed
manually:

```bash
rm -rf ~/.cache/plasmashell/qmlcache
systemctl --user restart plasma-plasmashell.service
```

**Panel shows an icon but no number** — your distribution's Plasma build may size panel
applets differently; make sure you are on Plasma 6.x and that the widget is the latest
version.

**The applet is not in Cinnamon's Applets list after installing** — Cinnamon scans the
applet directory at startup. Restart it with **Ctrl+Alt+Esc**, then check again.

**The applet's panel icon is blank or broken** — your icon theme does not provide
`audio-headphones` (Mint-Y does). Switch icon theme or change `ICON_NAME` at the top of
the applet's `applet.js`.

## Known issues

- **Desktop card text readability:** Plasma 6 desktop containments can hand applets a
  *wallpaper-adaptive color scheme* (e.g. the "Material You"-style schemes some wallpaper
  rotators set). If that scheme's text color is close to the widget card's dark background,
  the desktop card's text can be hard to read. The widget pins high-contrast text colors on
  the card to counter this, but some schemes may still get through — the **panel
  representation is unaffected** and is the recommended placement. If you see this, add it
  to your panel instead of the desktop.

## Credits

- [jabridge](https://github.com/Watchdog0x/jabridge) — the community tool that does the
  actual hard part (talking to the headset through the dongle)

## License

[MIT](LICENSE) — © 2026 ciberjohn
