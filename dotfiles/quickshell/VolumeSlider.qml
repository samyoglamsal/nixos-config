import QtQuick

// Chunky pill slider with the icon and percentage inside the track.
// Drag or click to set, scroll to nudge, click the icon to mute.
Rectangle {
    id: root

    Theme { id: theme }

    property real value: 0
    property bool muted: false
    property bool interactive: true
    signal moved(real v)
    signal muteToggled()

    // Follow the pointer directly while dragging rather than waiting for Pipewire.
    property real dragValue: 0
    readonly property real shown: Math.max(0, Math.min(1, area.dragging ? dragValue : value))

    implicitHeight: 36
    radius: 12
    color: theme.group

    Rectangle {
        id: fill
        height: parent.height
        // Never narrower than the icon, so the icon always sits on the fill.
        width: root.height + (root.width - root.height) * root.shown
        radius: root.radius
        color: root.muted ? theme.bg2 : theme.aqua
        Behavior on width { enabled: !area.dragging; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }

        // Grab handle
        Rectangle {
            visible: root.interactive && root.shown > 0.06
            anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
            width: 3
            height: area.dragging ? 20 : 14
            radius: 1.5
            color: root.muted ? theme.fgDim : theme.dark
            opacity: area.containsMouse || area.dragging ? 0.9 : 0.5
            Behavior on height { NumberAnimation { duration: 120 } }
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }
    }

    Text {
        width: root.height
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: root.muted ? "󰝟" : (root.shown < 0.34 ? "󰕿" : (root.shown < 0.67 ? "󰖀" : "󰕾"))
        color: root.muted ? theme.fg : theme.dark
        font.family: theme.font
        font.pixelSize: 18
    }

    Text {
        id: percent
        anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
        text: root.muted ? "Muted" : Math.round(root.shown * 100) + "%"
        // Switch to dark text once the fill passes underneath.
        color: !root.muted && fill.width > x + width / 2 ? theme.dark : theme.fg
        font.family: theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: area
        property bool dragging: false
        property bool onIcon: false
        property real startX: 0
        enabled: root.interactive
        visible: root.interactive
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true

        function update(x) {
            root.dragValue = Math.max(0, Math.min(1, (x - root.height + 8) / (root.width - root.height)));
            dragging = true;
            root.moved(root.dragValue);
        }
        onPressed: mouse => {
            startX = mouse.x;
            onIcon = mouse.x < root.height;
            if (!onIcon) update(mouse.x);
        }
        onPositionChanged: mouse => {
            if (pressed && (dragging || Math.abs(mouse.x - startX) > 4)) update(mouse.x);
        }
        onReleased: {
            if (onIcon && !dragging) root.muteToggled();
            dragging = false;
        }
        onCanceled: dragging = false
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
