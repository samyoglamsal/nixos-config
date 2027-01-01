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
    property bool ready: false   // the window exists, so the slide can start
    property real progress: open && ready ? 1 : 0
    Behavior on progress { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    function toggle() {
        monitor = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        open = !open;
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { scope.toggle(); }
    }

    Connections {
        target: UiState
        function onLauncherRequested() { scope.toggle(); }
    }

    LazyLoader {
        active: scope.open || scope.progress > 0   // stay alive for the slide out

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

            Component.onCompleted: Qt.callLater(() => scope.ready = true)
            Component.onDestruction: scope.ready = false
            Connections {
                target: scope
                // Reopened while still sliding away: start fresh.
                function onOpenChanged() { if (scope.open) { input.text = ""; input.forceActiveFocus(); } }
            }

            HyprlandFocusGrab { windows: [root]; active: true; onCleared: scope.open = false }

            screen: Quickshell.screens.find(s => s.name === scope.monitor) ?? Quickshell.screens[0]
            WlrLayershell.namespace: "shell-launcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 560 + 2 * theme.ear
            anchors.bottom: true
            implicitHeight: 452
            color: "transparent"

            // Rises out of the bottom edge
            Item {
                id: panel
                width: parent.width
                height: parent.height
                y: (1 - scope.progress) * height

                ConnectedShape { anchors.fill: parent; fromBottom: true }

                ColumnLayout {
                    anchors.fill: parent
                    anchors { margins: 14; leftMargin: theme.ear + 14; rightMargin: theme.ear + 14; bottomMargin: 6 }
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
                        property var pointer: null   // last pointer position, in window coordinates
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 2
                        model: root.results
                        highlightMoveDuration: 120
                        highlight: Surface { radius: 12; tint: theme.hover }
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
                                // Rows also move under a still pointer (slide in, scrolling), so only
                                // select when the pointer itself has moved within the window.
                                onPositionChanged: mouse => {
                                    const p = mapToItem(null, mouse.x, mouse.y);
                                    const last = list.pointer;
                                    list.pointer = p;
                                    if (last && Math.abs(p.x - last.x) + Math.abs(p.y - last.y) > 2)
                                        list.currentIndex = row.index;
                                }
                                onClicked: root.launch(row.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
