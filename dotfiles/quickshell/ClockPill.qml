import Quickshell
import QtQuick

// Date and time, styled like every other bar item: coloured icon, cream text, highlight on hover.
Item {
    id: root

    Theme { id: theme }

    property bool active: false   // calendar is open
    readonly property date now: clock.date
    readonly property string time: Qt.formatDateTime(now, "HH:mm")
    signal clicked()

    implicitWidth: row.width + 24
    implicitHeight: theme.pillHeight

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Surface {
        anchors.fill: parent
        radius: height / 2
        tint: theme.hover
        opacity: area.containsMouse || root.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰃭"
            color: theme.yellow
            font.family: theme.font
            font.pixelSize: theme.iconSize
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(root.now, "ddd d MMM")
            color: theme.fgDim
            font.family: theme.font
            font.pixelSize: theme.textSize
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 5
                RollingDigit {
                    required property int index
                    value: root.time.charAt(index)
                    color: theme.fg
                    font.family: theme.font
                    font.pixelSize: theme.textSize
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
