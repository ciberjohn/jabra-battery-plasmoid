/*
 * Jabra Headset Battery - Plasma 6 plasmoid (com.ciberjohn.jabrabattery)
 *
 * Shows the battery level of a Jabra headset connected through its USB dongle
 * (Link 370/380). Those dongles expose NO battery to upower or bluez, so the
 * level is polled from `jabridge battery` (https://github.com/Watchdog0x/jabridge)
 * every 60 seconds via the plasma5support "executable" data engine.
 *
 * Compact (panel): headset icon + percent, tooltip with details.
 * Full (desktop):  model name, big percent, jabridge status line,
 *                  last-update time and a Refresh button.
 *
 * The headset model name is parsed from the jabridge output, so any
 * jabridge-supported headset works (tested with an Evolve2 65).
 */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root


    property int percent: -1          // -1 = no headset / unknown
    property string modelName: "Jabra headset"
    property string statusLine: "waiting for jabridge\u2026"
    property string updatedText: "never"

    function poll() {
        batterySource.connectSource("jabridge battery")
    }

    Plasma5Support.DataSource {
        id: batterySource
        engine: "executable"
        onNewData: (sourceName, data) => {
            const out = ((data["stdout"] || "") + " " + (data["stderr"] || "")).trim();
            const m = out.match(/^(.+?):\s*(\d+)\s*%/);
            if (m) {
                root.modelName = m[1];
                root.percent = parseInt(m[2], 10);
                root.statusLine = out;
            } else {
                root.percent = -1;
                root.statusLine = out.length > 0 ? out : "no output from jabridge";
            }
            root.updatedText = Qt.formatDateTime(new Date(), "HH:mm:ss");
            disconnectSource(sourceName);
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.poll()
    }

    Component.onCompleted: root.poll()

    function batteryColor() {
        if (root.percent < 0) {
            return Kirigami.Theme.disabledTextColor;
        }
        if (root.percent < 20) {
            return Kirigami.Theme.negativeTextColor;
        }
        if (root.percent < 40) {
            return Kirigami.Theme.neutralTextColor;
        }
        return Kirigami.Theme.textColor;
    }

    compactRepresentation: PlasmaCore.ToolTipArea {
        // The panel layout sizes applets from the compact item's Layout
        // attached properties - implicitWidth alone is ignored and the applet
        // collapses to an icon-only slot (pattern: plasma-audio-visualizer).
        Layout.preferredWidth: compactRow.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.minimumWidth: compactRow.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.preferredHeight: compactRow.implicitHeight
        Layout.fillHeight: true

        mainText: root.modelName
        subText: root.percent >= 0 ? root.percent + "%" : root.statusLine
        icon: "audio-headset"

        RowLayout {
            id: compactRow
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                implicitWidth: Kirigami.Units.iconSizes.smallMedium
                implicitHeight: Kirigami.Units.iconSizes.smallMedium
                source: "audio-headset"
            }
            PC3.Label {
                text: root.percent >= 0 ? root.percent + "%" : "\u2013"
                color: root.batteryColor()
            }
        }
    }

    fullRepresentation: ColumnLayout {
        // Plasma 6 desktop containments can hand applets a wallpaper-derived
        // color scheme whose text is nearly invisible on the widget's own dark
        // card - pin readable text colors here (the card always has a dark frame).
        Kirigami.Theme.inherit: false
        Kirigami.Theme.textColor: "#f0f0f0"
        Kirigami.Theme.disabledTextColor: "#a0a0a0"

        spacing: 8
        Layout.minimumWidth: 220

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Kirigami.Icon {
                implicitWidth: 32
                implicitHeight: 32
                source: "audio-headset"
            }
            PC3.Label {
                text: root.modelName
                font.bold: true
                color: Kirigami.Theme.textColor
            }
        }

        PC3.Label {
            Layout.alignment: Qt.AlignHCenter
            text: root.percent >= 0 ? root.percent + "%" : "\u2013"
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 3
            color: root.batteryColor()
        }

        PC3.Label {
            Layout.alignment: Qt.AlignHCenter
            text: root.statusLine
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.textColor
        }

        PC3.Label {
            Layout.alignment: Qt.AlignHCenter
            text: "updated " + root.updatedText
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.disabledTextColor
        }

        PC3.Button {
            Layout.alignment: Qt.AlignHCenter
            icon.name: "view-refresh"
            text: "Refresh"
            onClicked: root.poll()
        }
    }
}
