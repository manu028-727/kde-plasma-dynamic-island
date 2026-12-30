import QtQuick
import org.kde.plasma.workspace.keyboardlayout as KeyboardLayout

// The current keyboard layout, and a short announcement when it changes.
Item {
    id: layouts

    property bool announcesChanges: true
    property int announcementMs: 3000
    property bool announcing: false

    readonly property var current: layout.layoutsList[layout.layout] ?? null
    readonly property int count: layout.layoutsList.length
    readonly property string shortName: current?.shortName ?? ""
    readonly property string displayName: current?.displayName || shortName
    readonly property string longName: current?.longName || displayName

    signal announced()

    function stop() {
        timer.stop();
        announcing = false;
    }

    KeyboardLayout.KeyboardLayout {
        id: layout

        // Empty until the current layout has been read, which arrives as a change as well. So
        // does editing the list of layouts, even when the current one stays the same.
        property string known: ""

        onLayoutChanged: {
            const names = layoutsList[layout.layout];
            if (!names)
                return ;

            const before = known;
            known = [names.shortName, names.displayName, names.longName].join();
            if (before === "" || before === known || !layouts.announcesChanges)
                return ;

            layouts.announcing = true;
            timer.restart();
            layouts.announced();
        }
    }

    Timer {
        id: timer

        interval: layouts.announcementMs
        onTriggered: layouts.announcing = false
    }
}
