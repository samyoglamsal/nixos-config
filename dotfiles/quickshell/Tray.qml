import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

// StatusNotifier tray icons. Left-click activates the app, right-click opens its menu.
RowLayout {
    spacing: 6

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: item

            required property var modelData

            implicitWidth: 18
            implicitHeight: 18
            Layout.alignment: Qt.AlignVCenter

            Image {
                anchors.fill: parent
                source: item.modelData.icon
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            QsMenuAnchor {
                id: menuAnchor
                menu: item.modelData.menu
                anchor.item: item
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton && item.modelData.hasMenu)
                        menuAnchor.open();
                    else
                        item.modelData.activate();
                }
            }
        }
    }
}
