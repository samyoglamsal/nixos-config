import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import QtQuick

// Volume overlay that rises out of the bottom edge on the focused monitor.
PanelWindow {
    id: osd
    Theme { id: theme }
    readonly property var audio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property real volume: audio ? audio.volume : 0
    readonly property bool muted: audio ? audio.muted : false
    property bool shown: false
    property bool ready: false
    property real progress: shown ? 1 : 0
    Behavior on progress { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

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
    implicitWidth: 280 + 2 * theme.ear
    implicitHeight: 54
    color: "transparent"
    visible: shown || progress > 0
    mask: Region {}

    Item {
        width: parent.width
        height: parent.height
        y: (1 - osd.progress) * height
        ConnectedShape { anchors.fill: parent; fromBottom: true }
        VolumeSlider {
            anchors { fill: parent; margins: 10; leftMargin: theme.ear + 10; rightMargin: theme.ear + 10; bottomMargin: 6 }
            interactive: false
            value: osd.volume
            muted: osd.muted
        }
    }
}
