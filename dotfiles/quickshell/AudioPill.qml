import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

// Default output volume. Scroll to adjust, left-click for a slider, right-click to mute.
Pill {
    id: root

    Theme { id: theme }

    required property var bar
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    bold: true
    iconColor: muted ? theme.fgDim : theme.rose
    icon: muted ? "󰝟" : (volume < 0.34 ? "󰕿" : (volume < 0.67 ? "󰖀" : "󰕾"))
    text: muted ? "muted" : Math.round(volume * 100) + "%"

    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    function setVolume(v) {
        if (sink && sink.audio)
            sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            if (sink && sink.audio) sink.audio.muted = !muted;
        } else {
            popup.toggle();
        }
    }
    onScrolled: wheel => setVolume(volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))

    BarPopup {
        id: popup
        bar: root.bar
        target: root
        padding: 10
        name: "audio"
        bodyWidth: 280
        bodyHeight: content.implicitHeight + 2 * padding
        onOpenChanged: UiState.volumePopupOpen = open

        ColumnLayout {
            id: content
            width: parent.width
            spacing: 8

            Text {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                text: root.sink ? root.sink.description : "No output device"
                color: theme.fgDim
                font.family: theme.font
                font.pixelSize: 12
                elide: Text.ElideRight
            }
            VolumeSlider {
                Layout.fillWidth: true
                value: root.volume
                muted: root.muted
                onMoved: v => root.setVolume(v)
                onMuteToggled: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.muted
            }
        }
    }
}
