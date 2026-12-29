import QtQuick
import "theme"

// Something that fades in and out. It leaves more quickly than it arrives, and arrives only
// once whatever it replaces has mostly left.
FocusScope {
    id: fader

    property bool shown: false
    // It is about to be shown. It is drawn already, too faint to be seen: the first time takes
    // longer than a frame, and that must not happen while the island moves.
    property bool warm: false
    // From 0, gone, to 1.
    property real presence: 0
    property bool completed: false
    // How long the one that arrives waits, in milliseconds.
    property int delay: Math.round(Theme.fadeOutDuration * 0.6)
    property int leaveDuration: Theme.fadeOutDuration

    readonly property real faint: warm ? 0.004 : 0

    opacity: Math.max(presence, faint)
    visible: opacity > 0
    Component.onCompleted: {
        presence = shown ? 1 : 0;
        completed = true;
    }
    onShownChanged: {
        if (!completed)
            return ;

        pause.duration = shown ? delay : 0;
        move.duration = shown ? Theme.fadeInDuration : leaveDuration;
        move.to = shown ? 1 : 0;
        animation.restart();
    }

    SequentialAnimation {
        id: animation

        PauseAnimation {
            id: pause
        }

        NumberAnimation {
            id: move

            target: fader
            property: "presence"
            easing.type: Easing.InOutQuad
        }
    }
}
