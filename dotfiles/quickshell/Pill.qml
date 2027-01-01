import QtQuick
import QtQuick.Layouts

// Icon + text on a transparent background; a glass highlight fades in on hover.
Rectangle {
    id: root

    Theme { id: theme }

    property string icon: ""
    property string text: ""
    property color iconColor: theme.blue
    property color textColor: theme.fg
    property bool critical: false
    property bool bold: false
    signal clicked(var mouse)
    signal scrolled(var wheel)

    implicitWidth: row.implicitWidth + 18
    implicitHeight: theme.pillHeight
    radius: height / 2
    color: critical ? theme.red : "transparent"

    Behavior on color { ColorAnimation { duration: 150 } }

    Glass {
        anchors.fill: parent
        radius: root.radius
        tint: theme.glassHover
        opacity: area.containsMouse ? (area.pressed ? 0.7 : 1) : 0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: root.critical ? theme.dark : root.iconColor
            font.family: theme.font
            font.pixelSize: theme.iconSize
        }
        Text {
            visible: root.text !== ""
            text: root.text
            color: root.critical ? theme.dark : root.textColor
            font.family: theme.font
            font.pixelSize: theme.textSize
            font.weight: root.bold ? Font.DemiBold : Font.Normal
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => root.clicked(mouse)
        onWheel: wheel => root.scrolled(wheel)
    }
}
