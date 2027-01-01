import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

// Bluetooth menu: on/off switch, known devices, and a search for new ones.
Pill {
    id: root

    Theme { id: theme }

    required property var bar
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter !== null && adapter.enabled
    readonly property var devices: adapter ? [...adapter.devices.values] : []
    readonly property var known: devices.filter(d => d.paired || d.bonded)
        .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
    // Devices that announce no name are almost always beacons, so leave them out.
    readonly property var nearby: devices.filter(d => !d.paired && !d.bonded && d.deviceName !== "")
        .sort((a, b) => a.name.localeCompare(b.name))
    readonly property bool anyConnected: known.some(d => d.connected)

    property bool searching: false
    property string pairingAddress: ""
    property string code: ""
    property string error: ""

    visible: adapter !== null
    icon: !on ? "󰂲" : anyConnected ? "󰂱" : "󰂯"
    iconColor: on ? theme.blue : theme.fgDim
    onClicked: popup.toggle()

    function search(start) {
        searching = start;
        if (adapter && adapter.enabled && adapter.discovering !== start)
            adapter.discovering = start;
    }

    function pick(device) {
        error = "";
        if (device.paired || device.bonded) {
            // BlueZ lets trusted devices reconnect straight after a disconnect,
            // so trust lasts only while the device is wanted.
            if (device.connected) {
                device.trusted = false;
                device.disconnect();
            } else {
                device.trusted = true;
                device.connect();
            }
        } else if (!pairProc.running) {
            code = "";
            pairingAddress = device.address;
            pairProc.running = true;
        }
    }

    onOnChanged: if (!on) { searching = false; error = ""; }

    Process {
        id: pairProc
        command: ["python3", Quickshell.shellDir + "/scripts/bt-pair.py", root.pairingAddress]
        stdout: SplitParser {
            onRead: line => {
                if (line.indexOf("code ") === 0) root.code = line.slice(5);
                else if (line.indexOf("fail ") === 0) root.error = line.slice(5);
                else if (line === "ok") root.search(false);
            }
        }
        onExited: { root.pairingAddress = ""; root.code = ""; }
    }

    BarPopup {
        id: popup
        bar: root.bar
        target: root
        padding: 10
        name: "bluetooth"
        bodyWidth: 280
        bodyHeight: content.implicitHeight + 2 * padding
        // Searching uses the radio, so stop it with the menu. Pairing carries on.
        onOpenChanged: if (!open) { root.search(false); root.error = ""; }

        ColumnLayout {
            id: content
            width: parent.width
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.bottomMargin: 4
                Text {
                    Layout.fillWidth: true
                    text: "Bluetooth"
                    color: theme.fg
                    font.family: theme.font
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
                Rectangle {
                    implicitWidth: 36
                    implicitHeight: 20
                    radius: 10
                    color: root.on ? theme.blue : theme.group
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Rectangle {
                        x: root.on ? parent.width - width - 3 : 3
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        radius: 7
                        color: root.on ? theme.dark : theme.fgDim
                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        onClicked: if (root.adapter) root.adapter.enabled = !root.on
                    }
                }
            }

            Repeater {
                model: ScriptModel { values: root.on ? root.known : [] }
                delegate: BluetoothRow {
                    required property var modelData
                    Layout.fillWidth: true
                    device: modelData
                    busy: root.pairingAddress === modelData.address
                    code: root.code
                    onPicked: root.pick(modelData)
                }
            }

            Text {
                visible: root.on && root.known.length === 0 && !root.searching
                Layout.leftMargin: 10
                Layout.bottomMargin: 4
                text: "No devices yet"
                color: theme.fgDim
                font.family: theme.font
                font.pixelSize: 12
            }

            TrayMenuRow { visible: root.on; separator: true }

            TrayMenuRow {
                visible: root.on
                label: root.searching ? "Searching… click to stop" : "Add a device"
                onPicked: root.search(!root.searching)
            }

            // New devices, scrolling once there are more than six
            ListView {
                id: found
                visible: root.searching && count > 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(count, 6) * 32
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: root.searching ? root.nearby : [] }
                delegate: BluetoothRow {
                    required property var modelData
                    width: found.width
                    device: modelData
                    busy: root.pairingAddress === modelData.address
                    code: root.code
                    onPicked: root.pick(modelData)
                }
            }

            Rectangle {
                visible: root.code !== ""
                Layout.fillWidth: true
                Layout.topMargin: 4
                implicitHeight: codeText.implicitHeight + 16
                radius: 8
                color: theme.group
                ColumnLayout {
                    id: codeText
                    anchors.centerIn: parent
                    spacing: 2
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Type on the new device, then Enter"
                        color: theme.fgDim
                        font.family: theme.font
                        font.pixelSize: 12
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.code
                        color: theme.fg
                        font.family: theme.font
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                        font.letterSpacing: 3
                    }
                }
            }

            Text {
                visible: root.error !== ""
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.topMargin: 4
                text: root.error
                wrapMode: Text.Wrap
                color: theme.red
                font.family: theme.font
                font.pixelSize: 12
            }
        }
    }

    // Lets the menu be opened from a keybind: qs ipc call bluetooth toggle
    IpcHandler {
        target: "bluetooth"
        enabled: root.bar.screen === Quickshell.screens[0]
        function toggle(): void { popup.toggle(); }
        function search(): void { root.search(!root.searching); }
    }
}
