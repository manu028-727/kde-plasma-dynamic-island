import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "theme"

// What the widget itself looks like where it was added: nothing, because the island floats in
// its own window. In Plasma's edit mode it shows up, so it can be selected, moved and removed.
Item {
    id: placeholder

    property bool editing: false
    property bool inPanel: false
    readonly property int size: Kirigami.Units.gridUnit * 3

    implicitWidth: inPanel && !editing ? 1 : size
    implicitHeight: inPanel ? 1 : size
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    Layout.maximumWidth: inPanel ? implicitWidth : Infinity

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width, placeholder.size)
        height: Math.min(parent.height, Math.round(width * 0.5))
        visible: placeholder.editing
        radius: height / 2
        color: Theme.island
        border.color: Theme.accent
        border.width: 1

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(Kirigami.Units.iconSizes.small, parent.height - 4)
            height: width
            source: "transform-move"
            color: Theme.text
        }
    }
}
