pragma Singleton
import Quickshell

// State shared between the bars and overlays.
Singleton {
    property bool volumePopupOpen: false
    property var openPopup: null   // the one bar menu that is open
    signal launcherRequested()
}
