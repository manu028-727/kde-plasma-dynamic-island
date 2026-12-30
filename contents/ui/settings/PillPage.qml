import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import ".."

KCM.SimpleKCM {
    id: page

    property alias cfg_mediaActivityEnabled: mediaActivityEnabled.checked
    property alias cfg_jobActivityEnabled: jobActivityEnabled.checked
    property alias cfg_levelActivityEnabled: levelActivityEnabled.checked
    property alias cfg_replaceLevelPopups: replaceLevelPopups.checked
    property alias cfg_alertActivityEnabled: alertActivityEnabled.checked
    property alias cfg_keyboardLayoutActivityEnabled: keyboardLayoutActivityEnabled.checked
    property alias cfg_microphoneDotEnabled: microphoneDotEnabled.checked
    property alias cfg_cameraSignEnabled: cameraSignEnabled.checked
    property alias cfg_ongoingPopupDurationSeconds: ongoingPopupDurationSeconds.value
    property alias cfg_bubbleEnabled: bubbleEnabled.checked
    property alias cfg_bubbleMedia: bubbleMedia.checked
    property alias cfg_bubbleJobs: bubbleJobs.checked
    property alias cfg_bubbleTimer: bubbleTimer.checked
    property string cfg_bubbleSide
    property string cfg_idleMode
    property string cfg_idleLeft
    property string cfg_idleRight
    property bool cfg_hideWhenIdle

    // One of the four, from two settings.
    readonly property string idle: cfg_hideWhenIdle ? "hide" : ["show", "black"].includes(cfg_idleMode) ? cfg_idleMode : "hover"
    readonly property var things: [
        {
            "value": "none",
            "text": i18nc("shown in the pill", "Nothing")
        },
        {
            "value": "time",
            "text": i18n("Time")
        },
        {
            "value": "date",
            "text": i18n("Date")
        },
        {
            "value": "day",
            "text": i18n("The day as a ring, with a clock")
        },
        {
            "value": "auto",
            "text": i18n("Battery, or the date without one")
        },
        {
            "value": "battery",
            "text": i18n("Battery")
        },
        {
            "value": "phone",
            "text": i18n("Battery of the phone")
        },
        {
            "value": "headphones",
            "text": i18n("Battery of the headphones")
        },
        {
            "value": "volume",
            "text": i18n("Volume")
        },
        {
            "value": "layout",
            "text": i18n("Keyboard layout")
        },
        {
            "value": "picture",
            "text": i18n("Your picture")
        }
    ]

    function chooseIdle(how) {
        cfg_hideWhenIdle = how === "hide";
        // It is still there for the next time it isn't hidden.
        if (how !== "hide")
            cfg_idleMode = how;

    }

    // Not a binding, because a click would end it.
    onIdleChanged: (idle === "hide" ? hides : idle === "black" ? black : idle === "show" ? shows : hover).checked = true

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("When nothing is going on")
        }

        IdlePreview {
            opacity: page.idle === "hide" ? 0.25 : 1
            mode: page.idle === "hide" ? page.cfg_idleMode : page.idle
            leftThing: page.cfg_idleLeft
            rightThing: page.cfg_idleRight
        }

        PlasmaRadioButton {
            id: hover

            Kirigami.FormData.label: i18n("The pill:")
            QQC2.ButtonGroup.group: ways
            text: i18n("Is black, and shows what you choose below while the pointer is on it")
            onToggled: page.chooseIdle("hover")
        }

        PlasmaRadioButton {
            id: shows

            QQC2.ButtonGroup.group: ways
            text: i18n("Always shows it")
            onToggled: page.chooseIdle("show")
        }

        PlasmaRadioButton {
            id: black

            QQC2.ButtonGroup.group: ways
            text: i18n("Is always black")
            onToggled: page.chooseIdle("black")
        }

        PlasmaRadioButton {
            id: hides

            QQC2.ButtonGroup.group: ways
            text: i18n("Is out of sight until something happens")
            onToggled: page.chooseIdle("hide")
        }

        Hint {
            visible: page.idle === "hide"
            text: i18n("To open the control center while it is hidden, set a shortcut on the Keyboard Shortcuts page.")
        }

        PlasmaComboBox {
            Kirigami.FormData.label: i18n("On the left:")
            enabled: shows.checked || hover.checked
            model: page.things
            chosen: page.cfg_idleLeft
            onPicked: (value) => page.cfg_idleLeft = value
        }

        PlasmaComboBox {
            Kirigami.FormData.label: i18n("On the right:")
            enabled: shows.checked || hover.checked
            model: page.things
            chosen: page.cfg_idleRight
            onPicked: (value) => page.cfg_idleRight = value
        }

        Hint {
            text: i18n("What there isn't, such as a phone in KDE Connect, is left out. New notifications, the microphone and the camera still have their signs, also on a black pill.")
        }

        QQC2.ButtonGroup {
            id: ways
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("What it shows")
        }

        PlasmaCheckBox {
            id: mediaActivityEnabled

            Kirigami.FormData.label: i18n("Show:")
            text: i18n("Music and videos")
        }

        PlasmaCheckBox {
            id: jobActivityEnabled

            text: i18n("Downloads and file transfers")
        }

        PlasmaCheckBox {
            id: levelActivityEnabled

            text: i18n("Changes of volume and brightness")
        }

        PlasmaCheckBox {
            id: alertActivityEnabled

            text: i18n("Charger, low battery, Bluetooth devices and power mode")
        }

        PlasmaCheckBox {
            id: keyboardLayoutActivityEnabled

            text: i18n("Keyboard layout changes")
        }

        PlasmaCheckBox {
            id: microphoneDotEnabled

            text: i18n("A dot while the microphone is in use")
        }

        PlasmaCheckBox {
            id: cameraSignEnabled

            text: i18n("A sign while the camera is in use")
        }

        SecondsBox {
            id: ongoingPopupDurationSeconds

            Kirigami.FormData.label: i18n("Open by itself for:")
        }

        Hint {
            text: i18n("For music, downloads and keyboard layouts. It stays open longer while the pointer is on it.")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Instead of Plasma's own pop-ups")
        }

        PlasmaCheckBox {
            id: replaceLevelPopups

            Kirigami.FormData.label: i18n("Switch off:")
            enabled: levelActivityEnabled.checked
            text: i18n("Plasma's pop-ups for volume and brightness")
            Accessible.description: levelHint.text
        }

        Hint {
            id: levelHint

            text: i18n("Plasma has one switch for all its pop-ups of this kind, so some others go as well, for example when the touchpad is switched off.")
        }

        Hint {
            text: i18n("Everything is put back when you untick this or remove the widget.")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Two things at once")
        }

        PlasmaCheckBox {
            id: bubbleEnabled

            Kirigami.FormData.label: i18n("Bubble:")
            text: i18n("Show the second one in a bubble next to the pill")
        }

        PlasmaCheckBox {
            id: bubbleMedia

            Kirigami.FormData.label: i18n("It may show:")
            enabled: bubbleEnabled.checked
            text: i18n("Music and videos")
            Accessible.name: Kirigami.FormData.label + " " + text
        }

        PlasmaCheckBox {
            id: bubbleJobs

            enabled: bubbleEnabled.checked
            text: i18n("Downloads and file transfers")
            Accessible.name: bubbleMedia.Kirigami.FormData.label + " " + text
        }

        PlasmaCheckBox {
            id: bubbleTimer

            enabled: bubbleEnabled.checked
            text: i18n("The focus timer")
            Accessible.name: bubbleMedia.Kirigami.FormData.label + " " + text
        }

        PlasmaCheckBox {
            id: bubbleOnTheLeft

            Kirigami.FormData.label: i18n("Side:")
            enabled: bubbleEnabled.checked
            text: i18n("On the left of the pill")
            checked: page.cfg_bubbleSide === "left"
            onToggled: page.cfg_bubbleSide = checked ? "left" : "right"
        }

        Hint {
            text: i18n("Where there is no room for it, it is on the other side.")
        }
    }
}
