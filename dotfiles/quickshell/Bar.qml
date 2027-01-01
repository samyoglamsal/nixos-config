import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    Theme { id: theme }

    WlrLayershell.namespace: "shell-bar"
    anchors { top: true; left: true; right: true }
    margins { top: 8; left: 10; right: 10 }
    implicitHeight: 40
    exclusiveZone: implicitHeight
    color: "transparent"

    SysInfo { id: sys }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Glass {
        anchors.fill: parent

        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Pill { icon: "󰣇"; iconColor: theme.blue; onClicked: Quickshell.execDetached(["qs", "ipc", "call", "launcher", "toggle"]) }
            Workspaces { screenName: bar.screen.name }
        }

        ClockPill {
            id: clockPill
            anchors.centerIn: parent
            active: calendarPopup.open
            onClicked: calendarPopup.toggle()
        }

        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Pill {
                visible: sys.mpd !== "off" && sys.mpd !== "" && sys.mpd !== "stop|"
                icon: sys.mpd.indexOf("play|") === 0 ? "󰐊" : "󰏤"
                text: sys.mpd.split("|").slice(1).join("|")
            }

            // System stats live in the dropdown only.
            Pill {
                id: stats
                icon: "󰍛"
                iconColor: theme.blue
                onClicked: statsPopup.toggle()
            }

            AudioPill { bar: bar }

            // Wired is the normal case, so only Wi-Fi and offline show in the bar.
            Pill {
                visible: sys.net !== "eth"
                icon: sys.net === "none" ? "󰌙" : sys.net.indexOf("wifi") === 0 ? "󰖩" : "󰈀"
                iconColor: sys.net === "none" ? theme.red : theme.yellow
                text: sys.net === "none" ? "Offline" : sys.net.indexOf("wifi") === 0 ? sys.net.slice(5) : ""
            }

            // Background apps, at the far right
            TrayPill { bar: bar }

        }
    }

    BarPopup {
        id: calendarPopup
        bar: bar
        target: clockPill
        padding: 10
        implicitWidth: cal.implicitWidth + 2 * padding
        implicitHeight: cal.implicitHeight + 2 * padding
        onOpenChanged: if (open) cal.offset = 0
        Calendar { id: cal; today: clock.date }
    }

    BarPopup {
        id: statsPopup
        bar: bar
        target: stats
        padding: 10
        implicitWidth: 216
        implicitHeight: statsList.implicitHeight + 2 * padding
        ColumnLayout {
            id: statsList
            width: parent.width
            spacing: 2
            StatRow { icon: "󰻠"; iconColor: theme.blue; label: "CPU usage"; value: sys.cpu }
            StatRow { icon: "󰍛"; iconColor: theme.purple; label: "Memory used"; value: sys.mem }
            StatRow { icon: "󰔏"; iconColor: theme.orange; label: "CPU temperature"; value: sys.temp }
            StatRow { icon: "󰢮"; iconColor: theme.red; label: "GPU temperature"; value: sys.gpuTemp }
            StatRow { icon: "󰋊"; iconColor: theme.green; label: "Disk free"; value: sys.diskFree }
            StatRow { icon: "󰆓"; iconColor: theme.aqua; label: "Disk activity"; value: Math.round(sys.diskBusy) + "%" }
            StatRow { icon: "󰏫"; iconColor: theme.blue; label: "Disk writes"; value: sys.diskWrite.toFixed(1) + " MB/s" }
            StatRow {
                icon: sys.net === "none" ? "󰌙" : sys.net === "eth" ? "󰈀" : "󰖩"
                iconColor: sys.net === "none" ? theme.red : theme.yellow
                label: "Network"
                value: sys.net === "none" ? "Offline" : sys.net === "eth" ? "Ethernet" : sys.net.slice(5)
            }
        }
    }
}
