import QtQuick

// Gruvbox dark palette and shared sizing. Each component creates its own instance.
QtObject {
    readonly property color glass: "#a61d2021"
    readonly property color popup: "#d91d2021"   // glass, denser than the bar so text stays readable
    readonly property color disabled: "#7c6f64"
    readonly property color group: "#14ffffff"
    readonly property color glassHover: "#1affffff"
    readonly property color outline: "#33ebdbb2"
    readonly property color bg2: "#504945"
    readonly property color fg: "#ebdbb2"
    readonly property color fgDim: "#a89984"
    readonly property color dark: "#1d2021"

    readonly property color red: "#fb4934"
    readonly property color green: "#b8bb26"
    readonly property color yellow: "#fabd2f"
    readonly property color blue: "#83a598"
    readonly property color purple: "#d3869b"
    readonly property color aqua: "#8ec07c"
    readonly property color orange: "#fe8019"

    readonly property string font: "BlexMono Nerd Font Propo"
    readonly property int textSize: 14
    readonly property int iconSize: 17
    readonly property int radius: 14
    readonly property int pillHeight: 28
}
