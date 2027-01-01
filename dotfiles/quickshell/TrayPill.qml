import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

// Windows-style overflow button: opens a drawer of background apps.
// Left-click an app to open it, right-click for its menu. Hidden when nothing is running.
Pill {
    id: root

    Theme { id: theme }

    required property var bar
    readonly property int count: SystemTray.items.values.length
    readonly property int cell: 40

    visible: count > 0
    onCountChanged: if (count === 0) { menu.close(); drawer.open = false; }
    icon: drawer.open ? "󰅃" : "󰅀"
    iconColor: theme.fg
    onClicked: drawer.toggle()

    BarPopup {
        id: drawer
        bar: root.bar
        target: root
        padding: 8
        extraWindows: [menu]
        name: "tray"
        bodyWidth: Math.max(1, Math.min(root.count, 4)) * root.cell + 2 * padding
        bodyHeight: Math.max(1, Math.ceil(root.count / 4)) * root.cell + 2 * padding
        onOpenChanged: if (!open) menu.close()

        Grid {
            columns: 4
            Repeater {
                model: SystemTray.items

                delegate: Rectangle {
                    id: app

                    required property var modelData
                    readonly property bool menuOpen: menu.open && menu.app === modelData

                    width: root.cell
                    height: root.cell
                    radius: 10
                    color: "transparent"
                    Surface {
                        anchors.fill: parent
                        radius: parent.radius
                        tint: theme.hover
                        opacity: area.containsMouse || app.menuOpen ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    }

                    Image {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        sourceSize: Qt.size(44, 44)
                        source: app.modelData.icon
                        fillMode: Image.PreserveAspectFit
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton || app.modelData.onlyMenu) {
                                if (app.menuOpen) menu.close();
                                else if (app.modelData.hasMenu) {
                                    const p = mapToItem(null, mouse.x, mouse.y);
                                    menu.show(app.modelData, p.x, p.y);
                                }
                            } else if (menu.open) {
                                menu.close();
                            } else {
                                app.modelData.activate();
                                drawer.open = false;
                            }
                        }
                    }
                }
            }
        }
    }

    TrayMenu {
        id: menu
        drawer: drawer
        onPicked: drawer.open = false
    }
}
