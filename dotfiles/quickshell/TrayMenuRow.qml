import QtQuick
import QtQuick.Layouts

// One line of the tray menu: an entry, a separator or the header.
Item {
    id: root

    Theme { id: theme }

    property string label: ""
    property string glyph: ""
    property string image: ""
    property bool separator: false
    property bool header: false
    property bool usable: true
    property bool submenu: false
    property bool danger: false
    signal picked()

    Layout.fillWidth: true
    implicitWidth: separator ? 0 : row.implicitWidth + 20
    implicitHeight: separator ? 9 : 30

    Rectangle {
        visible: root.separator
        anchors { left: parent.left; right: parent.right; margins: 4; verticalCenter: parent.verticalCenter }
        height: 1
        color: theme.outline
    }

    Rectangle {
        visible: !root.separator
        anchors.fill: parent
        radius: 8
        color: "transparent"
        Glass {
            anchors.fill: parent
            radius: parent.radius
            tint: theme.glassHover
            opacity: area.containsMouse ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }

        RowLayout {
            id: row
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            Text {
                visible: root.glyph !== ""
                text: root.glyph
                color: theme.yellow
                font.family: theme.font
                font.pixelSize: 15
            }
            Image {
                visible: root.image !== "" && root.glyph === ""
                source: root.image
                sourceSize: Qt.size(32, 32)
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                fillMode: Image.PreserveAspectFit
            }
            Text {
                Layout.fillWidth: true
                // Drop mnemonic underscores ("_Quit"), keep escaped ones ("__").
                text: root.label.replace(/_(.)/g, "$1")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.header ? theme.fgDim : !root.usable ? theme.disabled
                     : root.danger && area.containsMouse ? theme.red : theme.fg
                font.family: theme.font
                font.pixelSize: 13
                            }
            Text { visible: root.submenu; text: "󰅂"; color: theme.fgDim; font.family: theme.font; font.pixelSize: 15 }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.usable && !root.separator && !root.header
        hoverEnabled: enabled
        onClicked: root.picked()
    }
}
