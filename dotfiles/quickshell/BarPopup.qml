import Quickshell
import Quickshell.Hyprland
import QtQuick

// Menu that slides out of the bar under `target` and stays joined to it.
// Near the right edge it joins the screen edge too. Closes on an outside click.
PopupWindow {
    id: popup

    Theme { id: theme }

    required property var bar
    required property Item target
    property string name: ""
    property real bodyWidth: 200
    property real bodyHeight: 100
    property bool open: false
    property int padding: 10
    property var extraWindows: []   // also count as "inside" for outside-click closing
    property bool joinRight: false
    property real progress: open ? 1 : 0
    default property alias content: holder.data

    Behavior on progress { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    function toggle() {
        if (!open) {
            const limit = bar.width;
            let x = target.mapToItem(null, target.width / 2, 0).x - bodyWidth / 2;
            joinRight = x + bodyWidth > limit - 2 * theme.ear;
            if (joinRight) x = limit - bodyWidth;
            anchor.rect.x = Math.round(x - theme.ear);
        }
        open = !open;
    }

    // Opening one menu closes any other.
    onOpenChanged: {
        if (open) {
            const other = UiState.openPopup;
            UiState.openPopup = popup;
            if (other && other !== popup) other.open = false;
        } else if (UiState.openPopup === popup) {
            UiState.openPopup = null;
        }
    }

    visible: open || progress > 0
    color: "transparent"
    implicitWidth: bodyWidth + theme.ear * (joinRight ? 1 : 2)
    implicitHeight: bodyHeight + (joinRight ? theme.ear : 0)
    anchor.window: bar
    anchor.adjustment: PopupAdjustment.None   // Hyprland would otherwise keep a 4px gap to the edge
    anchor.rect.y: theme.barHeight

    HyprlandFocusGrab {
        windows: [popup, popup.bar].concat(popup.extraWindows)
        active: popup.open
        onCleared: popup.open = false
    }


    Item {
        width: parent.width
        height: parent.height
        clip: true

        Item {
            width: parent.width
            height: parent.height
            y: -(1 - popup.progress) * height

            ConnectedShape { anchors.fill: parent; joinRight: popup.joinRight }

            Item {
                id: holder
                x: theme.ear + popup.padding
                y: popup.padding
                width: popup.bodyWidth - 2 * popup.padding
                height: popup.bodyHeight - 2 * popup.padding
            }
        }
    }
}
