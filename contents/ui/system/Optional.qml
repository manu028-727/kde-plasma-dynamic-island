import QtQuick

// Something from backends/ that only works on some systems. Plasma's private modules come and
// go between versions and distribution packages, and a file that imports a missing one doesn't
// load. Loaded through here, that costs one feature instead of the whole island.
QtObject {
    id: optional

    // The file's name, without .qml.
    required property string backend
    // Values it needs from the start.
    property var initially: ({})
    property QtObject item: null
    // Whether it has been tried.
    property bool ready: false

    Component.onCompleted: {
        const component = Qt.createComponent("backends/" + backend + ".qml");
        if (component.status === Component.Ready)
            item = component.createObject(optional, initially);
        else
            console.info("Dynamic Island:", backend, "is not available here:", component.errorString().trim());
        ready = true;
    }
}
