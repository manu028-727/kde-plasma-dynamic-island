import QtQuick
import QtQuick.Layouts

// The closed island: the black pill with the current activity inside.
Item {
    id: pillView

    required property var app
    required property var controller
    // Whether the window around it is shown. Animations run on in a hidden window, so the
    // content is unloaded there.
    property bool live: true

    width: app.islandWidth
    height: app.islandHeight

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

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        spacing: 5

        Item {
            Layout.preferredWidth: pillView.app.compactArtworkSize
            Layout.preferredHeight: pillView.app.compactArtworkSize

            Loader {
                anchors.fill: parent
                active: pillView.live
                sourceComponent: pillView.controller.visualComponentFor(pillView.app.activityMode())
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Loader {
                anchors.fill: parent
                active: pillView.live && pillView.app.hasActivity
                sourceComponent: pillView.controller.compactComponentFor(pillView.app.activityMode())
            }
        }

        Rectangle {
            visible: !pillView.app.hasActivity
            Layout.preferredWidth: 5
            Layout.preferredHeight: 5
            radius: 3
            color: pillView.app.hasJobs ? "#42d77d" : pillView.app.isPlaying ? "#5ac8fa" : pillView.app.hasNotifications ? "#ff9f0a" : "#27272d"
            opacity: 0.95
        }
    }
}
