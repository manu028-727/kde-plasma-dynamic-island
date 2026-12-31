import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

// From plasma-nm.
QtObject {
    readonly property PlasmaNM.EnabledConnections radios: PlasmaNM.EnabledConnections {
    }
    readonly property PlasmaNM.Handler handler: PlasmaNM.Handler {
    }
    readonly property PlasmaNM.AvailableDevices devices: PlasmaNM.AvailableDevices {
    }
}
