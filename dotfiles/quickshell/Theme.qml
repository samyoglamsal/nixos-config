import QtQuick

// Rosé Pine palette and shared sizing. Each component creates its own instance.
QtObject {
    // Matte layers: lighter than the terminal background so the shell stands out from it
    readonly property color surface: "#322f4a"
    readonly property color group: "#232136"
    readonly property color hover: "#44415a"
    readonly property color outline: "#44415a"

    // Bar geometry
    readonly property int barHeight: 32
    readonly property int ear: 14

    readonly property color disabled: "#6e6a86"
    readonly property color bg2: "#44415a"
    readonly property color fg: "#e0def4"
    readonly property color fgDim: "#a5a1bd"
    readonly property color dark: "#191724"

    readonly property color red: "#eb6f92"
    readonly property color pine: "#3e8fb0"
    readonly property color yellow: "#f6c177"
    readonly property color blue: "#9ccfd8"
    readonly property color purple: "#c4a7e7"
    readonly property color rose: "#ebbcba"
    readonly property color orange: "#ea9a97"

    readonly property string font: "BlexMono Nerd Font Propo"
    readonly property int textSize: 13
    readonly property int iconSize: 15
    readonly property int radius: 14
    readonly property int pillHeight: 24
}
