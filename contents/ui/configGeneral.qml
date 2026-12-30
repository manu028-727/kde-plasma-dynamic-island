import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configPage

    property alias cfg_positionLocked: positionLocked.checked
    property alias cfg_hideInFullScreen: hideInFullScreen.checked
    property alias cfg_hideWhenIdle: hideWhenIdle.checked
    property int cfg_islandSizePercent
    property int cfg_textSizePercent
    property int cfg_transparencyPercent
    property alias cfg_levelActivityEnabled: levelActivityEnabled.checked
    property alias cfg_alertActivityEnabled: alertActivityEnabled.checked
    property alias cfg_microphoneDotEnabled: microphoneDotEnabled.checked
    property alias cfg_cameraSignEnabled: cameraSignEnabled.checked
    property alias cfg_dropToSendEnabled: dropToSendEnabled.checked
    property alias cfg_timerSoundEnabled: timerSoundEnabled.checked
    property alias cfg_focusMinutes: focusMinutes.value
    property alias cfg_breakMinutes: breakMinutes.value
    property alias cfg_replaceNotificationPopups: replaceNotificationPopups.checked
    property alias cfg_replaceLevelPopups: replaceLevelPopups.checked
    property alias cfg_mediaActivityEnabled: mediaActivityEnabled.checked
    property alias cfg_notificationActivityEnabled: notificationActivityEnabled.checked
    property alias cfg_jobActivityEnabled: jobActivityEnabled.checked
    property alias cfg_keyboardLayoutActivityEnabled: keyboardLayoutActivityEnabled.checked
    property alias cfg_unreadDotEnabled: unreadDotEnabled.checked
    property alias cfg_bubbleEnabled: bubbleEnabled.checked
    property alias cfg_bubbleMedia: bubbleMedia.checked
    property alias cfg_bubbleJobs: bubbleJobs.checked
    property alias cfg_bubbleTimer: bubbleTimer.checked
    property string cfg_bubbleSide
    property alias cfg_notificationShowImages: notificationShowImages.checked
    property alias cfg_notificationBodyCharacterLimit: notificationBodyCharacterLimit.value
    property alias cfg_notificationBodyLineLimit: notificationBodyLineLimit.value
    property alias cfg_notificationPopupDurationSeconds: notificationPopupDurationSeconds.value
    property alias cfg_ongoingPopupDurationSeconds: ongoingPopupDurationSeconds.value
    property string cfg_controlCenterLayoutJson: ""
    property alias cfg_controlCenterTitle: controlCenterTitle.checked

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Island")
        }

        PlasmaCheckBox {
            id: positionLocked

            Kirigami.FormData.label: i18n("Position:")
            text: i18n("Lock it")
        }

        Hint {
            text: i18n("Press and hold the island to move it. To put it back over the widget, right-click it and choose Reset position.")
        }

        PlasmaCheckBox {
            id: hideInFullScreen

            Kirigami.FormData.label: i18n("Full screen:")
            text: i18n("Hide while a window is full screen on its monitor")
        }

        PlasmaCheckBox {
            id: hideWhenIdle

            Kirigami.FormData.label: i18n("When idle:")
            text: i18n("Hide until something happens")
        }

        Hint {
            visible: hideWhenIdle.checked
            text: i18n("To open the control center while it is hidden, set a shortcut on the Keyboard Shortcuts page.")
        }

        PlasmaSlider {
            Kirigami.FormData.label: i18n("Size:")
            from: 75
            to: 150
            stepSize: 5
            value: configPage.cfg_islandSizePercent
            onValueChanged: configPage.cfg_islandSizePercent = Math.round(value)
        }

        PlasmaSlider {
            Kirigami.FormData.label: i18n("Text size:")
            from: 80
            to: 130
            stepSize: 5
            value: configPage.cfg_textSizePercent
            onValueChanged: configPage.cfg_textSizePercent = Math.round(value)
        }

        PlasmaSlider {
            Kirigami.FormData.label: i18n("Transparency:")
            from: 0
            to: 50
            stepSize: 5
            value: configPage.cfg_transparencyPercent
            onValueChanged: configPage.cfg_transparencyPercent = Math.round(value)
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
            id: notificationActivityEnabled

            text: i18n("Notifications")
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

        PlasmaCheckBox {
            id: dropToSendEnabled

            Kirigami.FormData.label: i18n("Drag and drop:")
            text: i18n("Send what is dropped on the island")
        }

        Hint {
            text: i18n("Hold files, a link or text over the island, and it asks for the device. That is for phones and computers that are connected through KDE Connect.")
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
            checked: configPage.cfg_bubbleSide === "left"
            onToggled: configPage.cfg_bubbleSide = checked ? "left" : "right"
        }

        Hint {
            text: i18n("Where there is no room for it, it is on the other side.")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Notifications")
        }

        SecondsBox {
            id: notificationPopupDurationSeconds

            Kirigami.FormData.label: i18n("Open by itself for:")
            spokenName: i18n("Notifications") + ": " + Kirigami.FormData.label
            enabled: notificationActivityEnabled.checked
        }

        PlasmaSpinBox {
            id: notificationBodyLineLimit

            Kirigami.FormData.label: i18n("Text, at most:")
            enabled: notificationActivityEnabled.checked
            from: 1
            to: 6
            textFromValue: (value, locale) => i18np("%1 line", "%1 lines", value)
            valueFromText: (text, locale) => configPage.numberIn(text, from, to)
        }

        PlasmaSpinBox {
            id: notificationBodyCharacterLimit

            spokenName: notificationBodyLineLimit.spokenName
            enabled: notificationActivityEnabled.checked
            from: 40
            to: 1000
            stepSize: 20
            editable: true
            textFromValue: (value, locale) => i18np("%1 character", "%1 characters", value)
            valueFromText: (text, locale) => configPage.numberIn(text, from, to)
        }

        PlasmaCheckBox {
            id: notificationShowImages

            Kirigami.FormData.label: i18n("Pictures:")
            text: i18n("Show them")
        }

        PlasmaCheckBox {
            id: unreadDotEnabled

            Kirigami.FormData.label: i18n("In the pill:")
            enabled: notificationActivityEnabled.checked
            text: i18n("A dot while there are new ones in the control center")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Instead of Plasma's own pop-ups")
        }

        PlasmaCheckBox {
            id: replaceNotificationPopups

            Kirigami.FormData.label: i18n("Switch off:")
            enabled: notificationActivityEnabled.checked
            text: i18n("Plasma's notification pop-ups")
            Accessible.description: notificationHint.text
        }

        Hint {
            id: notificationHint

            text: i18n("Plasma can only do this with Do not disturb. It stays on while this is ticked, and notifications make no sound. Ending Do not disturb in Plasma unticks this.")
        }

        PlasmaCheckBox {
            id: replaceLevelPopups

            enabled: levelActivityEnabled.checked
            text: i18n("Plasma's pop-ups for volume and brightness")
            Accessible.name: replaceNotificationPopups.Kirigami.FormData.label + " " + text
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
            Kirigami.FormData.label: i18n("Timers")
        }

        MinutesBox {
            id: focusMinutes

            Kirigami.FormData.label: i18n("Focus:")
            to: 180
        }

        MinutesBox {
            id: breakMinutes

            Kirigami.FormData.label: i18n("Break:")
            to: 60
        }

        PlasmaCheckBox {
            id: timerSoundEnabled

            Kirigami.FormData.label: i18n("Sound:")
            text: i18n("Play one when a timer is over")
        }

        Hint {
            text: i18n("You hear it during Do not disturb as well. Start a timer from the island's right-click menu, or from its tile in the control center.")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Control center")
        }

        PlasmaCheckBox {
            id: controlCenterTitle

            Kirigami.FormData.label: i18n("Title:")
            text: i18n("Show it above the tiles")
        }

        QQC2.Button {
            Kirigami.FormData.label: i18n("Tiles:")
            text: i18n("Back to the default layout")
            icon.name: "edit-undo"
            font.family: Kirigami.Theme.defaultFont.family
            enabled: configPage.cfg_controlCenterLayoutJson.length > 0
            onClicked: configPage.cfg_controlCenterLayoutJson = ""
        }

        Hint {
            text: i18n("To arrange the tiles, double-click the island to open the control center, then right-click a tile and choose Edit tiles.")
        }
    }

    function numberIn(text, from, to) {
        const number = parseInt(text);
        return isFinite(number) ? Math.max(from, Math.min(to, number)) : from;
    }

    component Hint: PlasmaLabel {
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        wrapMode: Text.Wrap
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        opacity: 0.75
    }

    component MinutesBox: PlasmaSpinBox {
        from: 1
        editable: true
        textFromValue: (value, locale) => i18np("%1 minute", "%1 minutes", value)
        valueFromText: (text, locale) => configPage.numberIn(text, from, to)
    }

    component SecondsBox: PlasmaSpinBox {
        from: 2
        to: 15
        textFromValue: (value, locale) => i18np("%1 second", "%1 seconds", value)
        valueFromText: (text, locale) => configPage.numberIn(text, from, to)
    }
}
