import QtQuick
import QtQuick.Layouts

// Month view; scroll or use the arrows to change month.
ColumnLayout {
    id: root
    Theme { id: theme }
    property date today: new Date()
    property int offset: 0
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        Pill { icon: "󰅁"; iconColor: theme.fgDim; onClicked: root.offset-- }
        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(root.first, "MMMM yyyy")
            color: theme.fg
            font.family: theme.font
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
        Pill { icon: "󰅂"; iconColor: theme.fgDim; onClicked: root.offset++ }
    }

    GridLayout {
        columns: 7
        rowSpacing: 0
        columnSpacing: 0
        Repeater {
            model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
            Text {
                required property string modelData
                Layout.preferredWidth: 30
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: theme.fgDim
                font.family: theme.font
                font.pixelSize: 12
            }
        }
        Repeater {
            model: 42
            Rectangle {
                id: cell
                required property int index
                readonly property date day: new Date(root.first.getFullYear(), root.first.getMonth(), 1 - root.first.getDay() + index)
                readonly property bool isToday: day.toDateString() === root.today.toDateString()
                Layout.preferredWidth: 30
                Layout.preferredHeight: 26
                radius: 13
                color: isToday ? theme.yellow : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: cell.day.getDate()
                    color: cell.isToday ? theme.dark : cell.day.getMonth() === root.first.getMonth() ? theme.fg : theme.disabled
                    font.family: theme.font
                    font.pixelSize: 13
                }
            }
        }
    }
}
