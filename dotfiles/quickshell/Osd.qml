import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import QtQuick

// Volume overlay near the bottom of the focused monitor.
PanelWindow {
    id: osd
    Theme { id: theme }
    readonly property var audio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property real volume: audio ? audio.volume : 0
    readonly property bool muted: audio ? audio.muted : false
    property bool shown: false
    property bool ready: false

    function flash() { if (ready && !UiState.volumePopupOpen) { shown = true; hide.restart(); } }
    onVolumeChanged: flash()
    onMutedChanged: flash()
    Timer { interval: 1500; running: true; onTriggered: osd.ready = true }
    Timer { id: hide; interval: 1300; onTriggered: osd.shown = false }

    screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name) ?? Quickshell.screens[0]
    WlrLayershell.namespace: "shell-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 80
    implicitWidth: 280
    implicitHeight: 52
    color: "transparent"
    visible: shown || box.opacity > 0
    mask: Region {}

    Rectangle {
        id: box
        anchors.fill: parent
        radius: 18
        color: "transparent"
        Glass { anchors.fill: parent; radius: parent.radius; tint: theme.popup }
        opacity: osd.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        VolumeSlider {
            anchors.fill: parent
            anchors.margins: 8
            interactive: false
            value: osd.volume
            muted: osd.muted
        }
    }
}
