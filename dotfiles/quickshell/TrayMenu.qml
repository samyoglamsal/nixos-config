import Quickshell
import QtQuick
import QtQuick.Layouts

// Right-click menu for a tray app, drawn in the bar's style. Submenus open in place.
PopupWindow {
    id: root

    Theme { id: theme }

    required property var drawer
    property var app: null
    property bool open: false
    property var path: []   // submenu entries we have descended into
    signal picked()

    function show(item, x, y) {
        path = [];
        app = item;
        anchor.rect.x = x;
        anchor.rect.y = y;
        open = true;
    }
    function close() { path = []; open = false; }

    visible: open && drawer.visible
    color: "transparent"
    anchor.window: drawer
    anchor.adjustment: PopupAdjustment.Slide
    implicitWidth: Math.max(190, Math.min(320, list.implicitWidth + 12))
    implicitHeight: list.implicitHeight + 12

    // Parent menus must stay open or their submenu entries are destroyed, so keep one
    // opener per level (the app's menu plus up to three nested submenus).
    QsMenuOpener { id: level0; menu: root.open && root.app ? root.app.menu : null }
    QsMenuOpener { id: level1; menu: root.path[0] ?? null }
    QsMenuOpener { id: level2; menu: root.path[1] ?? null }
    QsMenuOpener { id: level3; menu: root.path[2] ?? null }
    readonly property var entries: [level0, level1, level2, level3][path.length].children

    Rectangle {
        anchors.fill: parent
        radius: theme.radius
        color: "transparent"
        Surface { anchors.fill: parent; radius: parent.radius; tint: theme.surface; border.width: 1; border.color: theme.outline }
        opacity: root.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 130 } }

        ColumnLayout {
            id: list
            x: 6
            y: 6
            width: parent.width - 12
            spacing: 1

            // App name, or a back button inside a submenu
            TrayMenuRow {
                header: root.path.length === 0
                label: root.path.length > 0 ? root.path[root.path.length - 1].text
                     : root.app ? (root.app.title || root.app.tooltipTitle || root.app.id) : ""
                glyph: root.path.length > 0 ? "󰅁" : ""
                onPicked: root.path = root.path.slice(0, -1)
            }
            Rectangle { Layout.fillWidth: true; Layout.margins: 4; implicitHeight: 1; color: theme.outline }

            Repeater {
                model: root.entries

                delegate: TrayMenuRow {
                    required property var modelData
                    separator: modelData.isSeparator
                    label: modelData.text
                    image: modelData.icon
                    usable: modelData.enabled
                    submenu: modelData.hasChildren
                    glyph: modelData.buttonType === QsMenuButtonType.None ? ""
                         : modelData.buttonType === QsMenuButtonType.RadioButton
                           ? (modelData.checkState === Qt.Checked ? "󰐾" : "󰄰")
                           : (modelData.checkState === Qt.Checked ? "󰄲" : "󰄱")
                    danger: /^(quit|exit)\b/i.test(modelData.text.replace(/[_&]/g, ""))
                    onPicked: {
                        if (modelData.hasChildren) {
                            if (root.path.length < 3) root.path = root.path.concat([modelData]);
                        } else {
                            modelData.triggered();
                            root.close();
                            root.picked();
                        }
                    }
                }
            }
        }
    }
}
