import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

// Hyprland workspaces for one monitor; the visible one stretches.
Rectangle {
    id: root

    Theme { id: theme }

    property string screenName: ""

    implicitWidth: row.implicitWidth + 8
    implicitHeight: theme.pillHeight
    radius: height / 2
    color: theme.group

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: Hyprland.workspaces.values
                .filter(ws => ws.id > 0 && ws.monitor && ws.monitor.name === root.screenName)
                .sort((a, b) => a.id - b.id)

            delegate: Rectangle {
                id: ws

                required property var modelData

                implicitWidth: modelData.active ? 40 : 24
                implicitHeight: 20
                radius: 10
                color: modelData.urgent ? theme.red
                     : modelData.focused ? theme.yellow
                     : modelData.active ? theme.bg2 : "transparent"

                Behavior on implicitWidth { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 150 } }

                Glass {
                    anchors.fill: parent
                    radius: parent.radius
                    tint: theme.glassHover
                    opacity: area.containsMouse && !ws.modelData.focused ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }

                Text {
                    anchors.centerIn: parent
                    text: ws.modelData.name
                    font.family: theme.font
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: ws.modelData.focused || ws.modelData.urgent ? theme.dark
                         : ws.modelData.active ? theme.fg : theme.fgDim
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    // Hyprland's Lua config expects Lua dispatchers over IPC.
                    onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + ws.modelData.id + " })")
                }
            }
        }
    }
}
