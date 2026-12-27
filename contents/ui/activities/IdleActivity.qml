import QtQuick
import ".."

ActivityProvider {
    key: "idle"
    active: true
    priority: 0
    title: i18n("Control Center")
    subtitle: i18n("Brightness, audio, network, power")
    visualComponent: Component {
        Artwork {
            mode: "idle"
        }
    }
}
