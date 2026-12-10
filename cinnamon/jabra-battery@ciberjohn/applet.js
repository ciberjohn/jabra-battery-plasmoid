/*
 * Jabra Headset Battery - Cinnamon applet for Linux Mint
 * (uuid: jabra-battery@ciberjohn)
 *
 * Linux Mint port of the Plasma 6 plasmoid shipped in this repository
 * (contents/ui/main.qml). Same job, different desktop: Jabra headsets
 * behind a Link 370/380 USB dongle expose no battery to upower or bluez,
 * so the level is polled from `jabridge battery`
 * (https://github.com/Watchdog0x/jabridge) every 60 seconds.
 *
 * Panel: headset icon + live percentage, tooltip with model and status.
 * Left-click menu: model name, big percentage, jabridge status line,
 * last-update time and a Refresh item.
 *
 * The headset model name is parsed from the jabridge output, so any
 * jabridge-supported headset works (tested with an Evolve2 65).
 */

const Applet = imports.ui.applet;
const ByteArray = imports.byteArray;
const GLib = imports.gi.GLib;
const Mainloop = imports.mainloop;
const PopupMenu = imports.ui.popupMenu;
const St = imports.gi.St;

const POLL_INTERVAL_SECONDS = 60;

// Mint-Y (Linux Mint's default icon theme) ships audio-headphones but not
// audio-headset; audio-headphones exists in every major icon theme.
const ICON_NAME = "audio-headphones";

class JabraBatteryApplet extends Applet.TextIconApplet {
    constructor(metadata, orientation, panel_height, instance_id) {
        super(orientation, panel_height, instance_id);

        this.percent = -1;          // -1 = no headset / unknown
        this.modelName = "Jabra headset";
        this.statusLine = "waiting for jabridge\u2026";
        this.updatedText = "never";

        this.set_applet_icon_name(ICON_NAME);
        this.updateVisuals();

        this.menuManager = new PopupMenu.PopupMenuManager(this);
        this.menu = new Applet.AppletPopupMenu(this, orientation);
        this.menuManager.addMenu(this.menu);
        this.buildMenu();

        this._timeoutId = null;
        this.poll();
        this._timeoutId = Mainloop.timeout_add_seconds(POLL_INTERVAL_SECONDS, () => {
            this.poll();
            return true; // keep the timeout repeating
        });
    }

    poll() {
        let out = "";
        try {
            const [, stdout, stderr] = GLib.spawn_command_line_sync("jabridge battery");
            out = (ByteArray.toString(stdout) + " " + ByteArray.toString(stderr)).trim();
        } catch (e) {
            out = ""; // jabridge not on PATH or spawn failure
        }

        const match = out.match(/^(.+?):\s*(\d+)\s*%/);
        if (match) {
            this.modelName = match[1];
            this.percent = parseInt(match[2], 10);
            this.statusLine = out;
        } else {
            this.percent = -1;
            this.statusLine = out.length > 0 ? out : "no output from jabridge";
        }

        const now = new Date();
        const pad = (n) => (n < 10 ? "0" + n : "" + n);
        this.updatedText = pad(now.getHours()) + ":" + pad(now.getMinutes()) + ":" + pad(now.getSeconds());

        this.updateVisuals();
    }

    // null = default theme color (healthy / unknown)
    percentColor() {
        if (this.percent < 0) {
            return null;
        }
        if (this.percent < 20) {
            return "#e01b24"; // red
        }
        if (this.percent < 40) {
            return "#f57900"; // orange
        }
        return null;
    }

    updateVisuals() {
        const percentText = this.percent >= 0 ? this.percent + "%" : "\u2013";
        const color = this.percentColor();

        this.set_applet_label(percentText);
        this.set_applet_tooltip(
            this.modelName + (this.percent >= 0 ? " \u2014 " + this.percent + "%" : " \u2014 " + this.statusLine)
        );
        if (this._applet_label) {
            this._applet_label.style = color ? "color: " + color + ";" : "";
        }

        if (this._percentItem) {
            this._modelItem.label.text = this.modelName;
            this._percentItem.label.text = percentText;
            this._percentItem.label.style =
                "font-size: 22px; font-weight: bold;" + (color ? " color: " + color + ";" : "");
            this._statusItem.label.text = this.statusLine;
            this._updatedItem.label.text = "updated " + this.updatedText;
        }
    }

    buildMenu() {
        // information lines: present, but never hover-highlighted or clickable
        const info = (text, style) => {
            const item = new PopupMenu.PopupMenuItem(text, { reactive: false, hover: false });
            item.label.style = style || "";
            this.menu.addMenuItem(item);
            return item;
        };

        this._modelItem = info(this.modelName, "font-weight: bold;");
        this._percentItem = info("\u2013", "font-size: 22px; font-weight: bold;");
        this._statusItem = info(this.statusLine);
        this._updatedItem = info("updated " + this.updatedText);

        this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());

        const refreshItem = new PopupMenu.PopupIconMenuItem(
            "Refresh", "view-refresh", St.IconType.SYMBOLIC
        );
        refreshItem.connect("activate", () => this.poll());
        this.menu.addMenuItem(refreshItem);
    }

    on_applet_clicked(event) {
        this.menu.toggle();
    }

    on_applet_removed_from_panel() {
        if (this._timeoutId) {
            Mainloop.source_remove(this._timeoutId);
            this._timeoutId = null;
        }
    }
}

function main(metadata, orientation, panel_height, instance_id) {
    return new JabraBatteryApplet(metadata, orientation, panel_height, instance_id);
}
