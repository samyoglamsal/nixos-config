import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

// Notification service plus toasts at the top right of the focused monitor.
PanelWindow {
    id: root
    Theme { id: theme }

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => n.tracked = true
    }

    screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name) ?? Quickshell.screens[0]
    WlrLayershell.namespace: "shell-notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    anchors { top: true; right: true }
    margins { top: 10; right: 10 }
    implicitWidth: 360
    implicitHeight: Math.max(1, list.implicitHeight)
    color: "transparent"
    visible: server.trackedNotifications.values.length > 0

    ColumnLayout {
        id: list
        width: parent.width
        spacing: 8
        Repeater {
            model: server.trackedNotifications
            Rectangle {
                id: toast
                required property var modelData
                readonly property bool urgent: modelData.urgency === NotificationUrgency.Critical
                Layout.fillWidth: true
                implicitHeight: body.implicitHeight + 28
                radius: theme.radius
                color: "transparent"
                border.width: urgent ? 1 : 0
                border.color: theme.red
                Surface { anchors.fill: parent; radius: parent.radius; tint: theme.surface; border.width: 1; border.color: theme.outline; z: -1 }
                opacity: 0
                Component.onCompleted: opacity = 1
                Behavior on opacity { NumberAnimation { duration: 200 } }

                Timer {
                    running: !toast.urgent && !hover.hovered
                    interval: toast.modelData.expireTimeout > 0 ? toast.modelData.expireTimeout : 6000
                    onTriggered: toast.modelData.expire()
                }
                HoverHandler { id: hover }
                MouseArea { anchors.fill: parent; onClicked: toast.modelData.dismiss() }

                ColumnLayout {
                    id: body
                    x: 16; y: 14
                    width: parent.width - 32
                    spacing: 4
                    Text { Layout.fillWidth: true; visible: text !== ""; text: toast.modelData.appName; textFormat: Text.PlainText; color: toast.urgent ? theme.red : theme.yellow; font.family: theme.font; font.pixelSize: 12; elide: Text.ElideRight }
                    Text { Layout.fillWidth: true; text: toast.modelData.summary; textFormat: Text.PlainText; color: theme.fg; font.family: theme.font; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Text { Layout.fillWidth: true; visible: text !== ""; text: toast.modelData.body; textFormat: Text.PlainText; color: theme.fgDim; font.family: theme.font; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight }
                    RowLayout {
                        visible: toast.modelData.actions.length > 0
                        Repeater {
                            model: toast.modelData.actions
                            Pill { required property var modelData; text: modelData.text; textColor: theme.rose; onClicked: modelData.invoke() }
                        }
                    }
                }
            }
        }
    }
}
