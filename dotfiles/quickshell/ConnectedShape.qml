import QtQuick
import QtQuick.Shapes

// Panel that grows out of a screen edge. Concave "ears" blend it into the edge.
// joinRight: also flush with the right screen edge, with the ear below it instead.
Shape {
    id: root

    Theme { id: theme }

    property real ear: theme.ear
    property real corner: theme.radius
    property bool joinRight: false
    property bool fromBottom: false

    preferredRendererType: Shape.CurveRenderer
    transform: Scale { origin.y: root.height / 2; yScale: root.fromBottom ? -1 : 1 }

    ShapePath {
        strokeWidth: -1
        fillColor: theme.surface
        PathSvg {
            path: {
                const w = root.width, h = root.height, e = root.ear, r = root.corner;
                if (w < 2 * (e + r) || h < e + r) return "";
                const arc = (rad, sweep, x, y) => `A ${rad} ${rad} 0 0 ${sweep} ${x} ${y} `;
                if (root.joinRight) {
                    const b = h - e;
                    return "M 0 0 " + arc(e, 1, e, e) + `L ${e} ${b - r} ` + arc(r, 0, e + r, b)
                         + `L ${w - e} ${b} ` + arc(e, 1, w, b + e) + `L ${w} 0 Z`;
                }
                return "M 0 0 " + arc(e, 1, e, e) + `L ${e} ${h - r} ` + arc(r, 0, e + r, h)
                     + `L ${w - e - r} ${h} ` + arc(r, 0, w - e, h - r) + `L ${w - e} ${e} ` + arc(e, 1, w, 0) + "Z";
            }
        }
    }
}
