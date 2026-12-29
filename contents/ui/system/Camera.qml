import QtQuick

// Whether a camera is in use.
Item {
    id: camera

    readonly property int count: backend.item?.count ?? 0
    readonly property bool inUse: count > 0
    readonly property string description: count > 1 ? i18np("%1 camera in use", "%1 cameras in use", count) : inUse ? i18n("Camera in use") : ""

    Optional {
        id: backend

        backend: "Camera"
    }
}
