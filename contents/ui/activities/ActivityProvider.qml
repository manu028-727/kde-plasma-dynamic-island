import QtQuick

// Something the island can show. While active, the one with the highest priority is in the
// pill. To add one, make a file like MediaActivity.qml and list it in main.qml.
QtObject {
    property string key: ""
    property bool active: false
    property int priority: 0
    property string title: ""
    property string subtitle: ""
    // How long it stays open when it opens by itself.
    property int autoCloseMs: 3000

    // The round picture on the left of the pill, the rest of the pill, and the open island.
    property Component visualComponent
    property Component compactComponent
    property Component expandedComponent
}
