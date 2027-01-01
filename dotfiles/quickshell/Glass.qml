import QtQuick

// Liquid-glass surface: translucent tint, a soft sheen from above and a rim that
// catches light at the top-left and bottom-right. Hyprland supplies the blur behind it.
Item {
    id: root

    Theme { id: theme }

    property real radius: theme.radius
    property color tint: theme.glass

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.tint
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#14ffffff" }
            GradientStop { position: 0.45; color: "#06ffffff" }
            GradientStop { position: 0.55; color: "#00ffffff" }
            GradientStop { position: 1.0; color: "#08ffffff" }
        }
    }

    Canvas {
        id: rim
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const g = c.createLinearGradient(0, 0, width, height);
            g.addColorStop(0.0, "rgba(255,255,255,0.32)");
            g.addColorStop(0.3, "rgba(255,255,255,0.12)");
            g.addColorStop(0.7, "rgba(255,255,255,0.08)");
            g.addColorStop(1.0, "rgba(255,255,255,0.24)");
            c.strokeStyle = g;
            c.lineWidth = 1;
            c.beginPath();
            c.roundedRect(0.5, 0.5, width - 1, height - 1, root.radius, root.radius);
            c.stroke();
        }
    }
}
