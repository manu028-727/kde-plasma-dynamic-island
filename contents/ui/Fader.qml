import QtQuick
import "theme"

// Something that fades in and out. It leaves more quickly than it arrives, and arrives only
// once whatever it replaces has mostly left.
FocusScope {
    id: fader

    property bool shown: false
    // From 0, gone, to 1.
    property real presence: 0
    property bool completed: false
    // How long the one that arrives waits, in milliseconds.
    property int delay: Math.round(Theme.fadeOutDuration * 0.6)

    opacity: presence
    visible: presence > 0
    Component.onCompleted: {
        presence = shown ? 1 : 0;
        completed = true;
    }
    onShownChanged: {
        if (!completed)
            return ;

        pause.duration = shown ? delay : 0;
        move.duration = shown ? Theme.fadeInDuration : Theme.fadeOutDuration;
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
