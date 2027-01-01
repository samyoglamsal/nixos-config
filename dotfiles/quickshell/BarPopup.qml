import Quickshell
import Quickshell.Hyprland
import QtQuick

// Rounded popup centred under `target`; fades in, closes on an outside click.
PopupWindow {
    id: popup

    Theme { id: theme }

    required property var bar
    required property Item target
    property bool open: false
    property int padding: 16
    property var extraWindows: []   // also count as "inside" for outside-click closing
    default property alias content: holder.data

    function toggle() {
        if (!open) {
            const x = target.mapToItem(null, target.width / 2, 0).x - implicitWidth / 2;
            anchor.rect.x = Math.max(0, Math.min(x, bar.width - implicitWidth));
        }
        open = !open;
    }

    visible: open || box.opacity > 0
    color: "transparent"
    anchor.window: bar
    anchor.rect.y: bar.implicitHeight + 8

    HyprlandFocusGrab {
        windows: [popup, popup.bar].concat(popup.extraWindows)
        active: popup.open
        onCleared: popup.open = false
    }

    Rectangle {
        id: box
        width: parent.width
        height: parent.height
        radius: theme.radius
        color: "transparent"
        Glass { anchors.fill: parent; radius: parent.radius; tint: theme.popup }
        opacity: popup.open ? 1 : 0
        y: popup.open ? 0 : -8
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

        Item {
            id: holder
            anchors.fill: parent
            anchors.margins: popup.padding
        }
    }
}
