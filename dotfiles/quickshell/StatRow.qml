import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    Theme { id: theme }
    property string icon
    property string label
    property string value
    property color iconColor: theme.blue
    Layout.fillWidth: true
    spacing: 8
    Text { Layout.preferredWidth: 18; horizontalAlignment: Text.AlignHCenter; text: root.icon; color: root.iconColor; font.family: theme.font; font.pixelSize: 15 }
    Text { Layout.fillWidth: true; text: root.label; color: theme.fgDim; font.family: theme.font; font.pixelSize: 13 }
    Text { Layout.maximumWidth: 110; elide: Text.ElideRight; text: root.value; color: theme.fg; font.family: theme.font; font.pixelSize: 13 }
}
