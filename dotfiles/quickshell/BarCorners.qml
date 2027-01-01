import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes

// Small curves where the bar meets the sides of the screen, matching the menus.
PanelWindow {
    id: root

    Theme { id: theme }

    required property var modelData
    screen: modelData
    WlrLayershell.namespace: "shell-corners"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; left: true; right: true }
    margins.top: theme.barHeight
    implicitHeight: theme.ear
    color: "transparent"
    mask: Region {}   // clicks pass through

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: theme.surface
            PathSvg {
                path: {
                    const w = root.width, e = theme.ear;
                    return `M 0 0 H ${e} A ${e} ${e} 0 0 0 0 ${e} Z M ${w} 0 H ${w - e} A ${e} ${e} 0 0 1 ${w} ${e} Z`;
                }
            }
        }
    }
}
