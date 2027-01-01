import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

// App launcher. Toggle with: qs ipc call launcher toggle
// The window only exists while open: a live text field keeps a mouse cursor set,
// which can crash Quickshell if it exits during a reload.
Scope {
    id: scope

    property bool open: false
    property string monitor: ""

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            scope.monitor = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
            scope.open = !scope.open;
        }
    }

    LazyLoader {
        active: scope.open

        PanelWindow {
            id: root
            Theme { id: theme }

            readonly property var results: {
                const q = input.text.trim().toLowerCase();
                return DesktopEntries.applications.values
                    .filter(a => !a.noDisplay && (a.name + " " + a.genericName).toLowerCase().includes(q))
                    .sort((a, b) => (b.name.toLowerCase().startsWith(q) - a.name.toLowerCase().startsWith(q)) || a.name.localeCompare(b.name));
            }

            function launch(app) { if (app) { scope.open = false; app.execute(); } }

            HyprlandFocusGrab { windows: [root]; active: true; onCleared: scope.open = false }

            screen: Quickshell.screens.find(s => s.name === scope.monitor) ?? Quickshell.screens[0]
            WlrLayershell.namespace: "shell-launcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 560
            implicitHeight: 452
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                radius: 18
                color: "transparent"
                Glass { anchors.fill: parent; radius: parent.radius; tint: theme.popup }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 46
                        radius: 12
                        color: theme.group
                        Text { id: glass; x: 16; anchors.verticalCenter: parent.verticalCenter; text: "󰍉"; color: theme.yellow; font.family: theme.font; font.pixelSize: 19 }
                        TextInput {
                            id: input
                            anchors { left: glass.right; leftMargin: 12; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                            focus: true
                            clip: true
                            color: theme.fg
                            selectionColor: theme.bg2
                            font.family: theme.font
                            font.pixelSize: 16
                            onTextChanged: list.currentIndex = 0
                            Component.onCompleted: forceActiveFocus()
                            Keys.onEscapePressed: scope.open = false
                            Keys.onUpPressed: list.decrementCurrentIndex()
                            Keys.onDownPressed: list.incrementCurrentIndex()
                            onAccepted: root.launch(root.results[list.currentIndex])
                            Text { visible: input.text === ""; text: "Search apps"; color: theme.fgDim; font: input.font }
                        }
                    }

                    ListView {
                        id: list
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 2
                        model: root.results
                        highlightMoveDuration: 120
                        highlight: Glass { radius: 12; tint: theme.glassHover }
                        delegate: Item {
                            id: row
                            required property var modelData
                            required property int index
                            width: list.width
                            height: 44
                            Image {
                                id: icon
                                x: 12; width: 26; height: 26
                                anchors.verticalCenter: parent.verticalCenter
                                sourceSize: Qt.size(52, 52)
                                source: Quickshell.iconPath(row.modelData.icon, true) || Quickshell.iconPath("application-x-executable")
                            }
                            Text {
                                anchors { left: icon.right; leftMargin: 12; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                                text: row.modelData.name
                                elide: Text.ElideRight
                                color: theme.fg
                                font.family: theme.font
                                font.pixelSize: 15
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onPositionChanged: list.currentIndex = row.index
                                onClicked: root.launch(row.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
