import QtQuick
import org.kde.taskmanager as TaskManager
import "../placement/IslandPlacement.js" as Placement

// Says whether the window on top of one screen is full screen: a film, a game, a slideshow.
Item {
    id: watch

    property var screen: null
    property bool watching: true
    property bool active: false

    onWatchingChanged: Qt.callLater(watch.recount)

    function recount() {
        const windows = [];
        for (let i = 0; i < entries.count; ++i)
            windows.push(entries.objectAt(i));
        active = watching && Placement.fullScreenOnTop(windows);
    }

    TaskManager.VirtualDesktopInfo {
        id: desktops
    }

    TaskManager.ActivityInfo {
        id: activities
    }

    TaskManager.TasksModel {
        id: tasks

        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByScreen: true
        screenGeometry: watch.screen ? Qt.rect(watch.screen.x, watch.screen.y, watch.screen.width, watch.screen.height) : Qt.rect(0, 0, 0, 0)
        filterByVirtualDesktop: true
        virtualDesktop: desktops.currentDesktop
        filterByActivity: true
        activity: activities.currentActivity
    }

    Instantiator {
        id: entries

        active: watch.watching
        model: tasks
        onObjectAdded: Qt.callLater(watch.recount)
        onObjectRemoved: Qt.callLater(watch.recount)

        delegate: QtObject {
            readonly property bool fullScreen: model.IsFullScreen === true
            readonly property bool minimized: model.IsMinimized === true
            readonly property int order: model.StackingOrder !== undefined ? model.StackingOrder : 0

            onFullScreenChanged: Qt.callLater(watch.recount)
            onMinimizedChanged: Qt.callLater(watch.recount)
            onOrderChanged: Qt.callLater(watch.recount)
        }
    }
}
