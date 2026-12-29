import QtQuick
import org.kde.pipewire.monitor as Monitor

// Whether an application uses a camera, as Plasma's own sign for it finds out. Plasma says so
// when it changes, nothing is polled.
QtObject {
    readonly property int count: monitor.runningCount
    readonly property Monitor.MediaMonitor monitor: Monitor.MediaMonitor {
        role: Monitor.MediaRole.Camera
    }
}
