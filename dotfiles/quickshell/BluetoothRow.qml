import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

// One device in the Bluetooth menu. Click to connect or disconnect; the bin forgets it.
Item {
    id: root

    Theme { id: theme }

    required property var device
    property string code: ""       // pairing code to type on the device
    property bool busy: false
    property bool confirming: false
    readonly property bool known: device.paired || device.bonded
    signal picked()

    readonly property string status: {
        if (confirming) return "Forget?";
        if (busy) return code !== "" ? "" : "Pairing…";
        if (device.state === BluetoothDeviceState.Connecting) return "Connecting…";
        if (device.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…";
        if (device.connected) return device.batteryAvailable ? Math.round(device.battery * 100) + "%" : "Connected";
        return "";
    }
    readonly property bool showBattery: !confirming && !busy && device.batteryAvailable
        && device.state === BluetoothDeviceState.Connected
    readonly property string glyph: {
        const i = device.icon;
        if (i.indexOf("keyboard") >= 0) return "󰌌";
        if (i.indexOf("mouse") >= 0 || i.indexOf("tablet") >= 0) return "󰍽";
        if (i.indexOf("gaming") >= 0) return "󰊴";
        if (i.indexOf("phone") === 0) return "󰏲";
        if (i.indexOf("computer") >= 0) return "󰌢";
        if (i.indexOf("audio") >= 0) return "󰋋";
        return "󰂯";
    }

    implicitHeight: 32

    HoverHandler {
        id: hover
        onHoveredChanged: if (!hovered) root.confirming = false
    }

    Surface {
        anchors.fill: parent
        radius: 8
        tint: theme.hover
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.confirming ? root.confirming = false : root.picked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 8

        Text {
            Layout.preferredWidth: 18
            horizontalAlignment: Text.AlignHCenter
            text: root.glyph
            color: root.device.connected ? theme.blue : theme.fgDim
            font.family: theme.font
            font.pixelSize: 15
        }
        Text {
            Layout.fillWidth: true
            text: root.device.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: theme.fg
            font.family: theme.font
            font.pixelSize: 13
        }
        // Battery level, for devices that report one
        Rectangle {
            visible: root.showBattery
            implicitWidth: 40
            implicitHeight: 6
            radius: 3
            color: theme.group
            Rectangle {
                readonly property real level: Math.max(0, Math.min(1, root.device.battery))
                // Never narrower than its own rounding, so a low battery still shows a dot
                width: level > 0 ? Math.max(height, parent.width * level) : 0
                height: parent.height
                radius: parent.radius
                color: level <= 0.15 ? theme.red : level <= 0.3 ? theme.yellow : theme.blue
                Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 150 } }
            }
        }
        Text {
            visible: text !== ""
            text: root.status
            color: root.confirming ? theme.red : theme.fgDim
            font.family: theme.font
            font.pixelSize: 12
        }
        Text {
            visible: root.known && hover.hovered
            text: "󰩺"
            color: bin.containsMouse || root.confirming ? theme.red : theme.fgDim
            font.family: theme.font
            font.pixelSize: 15
            MouseArea {
                id: bin
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                onClicked: {
                    if (root.confirming) root.device.forget();
                    else root.confirming = true;
                }
            }
        }
    }
}
