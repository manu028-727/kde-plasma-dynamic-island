import QtQuick

// The closed island: the black pill with the current activity inside.
Item {
    id: pillView

    required property var app
    // Whether the window around it is shown. Animations run on in a hidden window, so the
    // content is unloaded there.
    property bool live: true

    width: app.pillWidth
    height: app.pillHeight

    Rectangle {
        id: capsule

        anchors.fill: parent
        radius: height / 2
        color: "#030304"
        border.color: "#16161b"
        border.width: 1

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 1
            height: Math.max(1, parent.height * 0.38)
            radius: capsule.radius
            color: "#22222a"
            opacity: 0.12
        }
    }

    PillContent {
        app: pillView.app
        live: pillView.live
    }
}
