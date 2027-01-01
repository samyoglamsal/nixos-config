import QtQuick

// A single character that rolls upward when it changes.
Item {
    id: root

    property string value: ""
    property string previous: ""
    property color color: "white"
    property font font
    property real progress: 1

    implicitWidth: current.implicitWidth
    implicitHeight: current.implicitHeight
    clip: true

    onValueChanged: {
        previous = current.text;
        current.text = value;
        if (previous !== "") roll.restart();
    }

    NumberAnimation { id: roll; target: root; property: "progress"; from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }

    Text {
        text: root.previous
        visible: root.progress < 1
        y: -root.progress * root.height
        opacity: 1 - root.progress
        color: root.color
        font: root.font
    }
    Text {
        id: current
        y: (1 - root.progress) * root.height
        opacity: root.progress
        color: root.color
        font: root.font
    }
}
