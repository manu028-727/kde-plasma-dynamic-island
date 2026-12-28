import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configPage

    property alias cfg_positionLocked: positionLocked.checked
    property alias cfg_hideInFullScreen: hideInFullScreen.checked
    property alias cfg_mediaActivityEnabled: mediaActivityEnabled.checked
    property alias cfg_notificationActivityEnabled: notificationActivityEnabled.checked
    property alias cfg_jobActivityEnabled: jobActivityEnabled.checked
    property alias cfg_keyboardLayoutActivityEnabled: keyboardLayoutActivityEnabled.checked
    property alias cfg_notificationShowImages: notificationShowImages.checked
    property alias cfg_notificationBodyCharacterLimit: notificationBodyCharacterLimit.value
    property alias cfg_notificationBodyLineLimit: notificationBodyLineLimit.value
    property alias cfg_notificationPopupDurationSeconds: notificationPopupDurationSeconds.value
    property alias cfg_ongoingPopupDurationSeconds: ongoingPopupDurationSeconds.value
    property string cfg_controlCenterLayoutJson: ""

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
            id: keyboardLayoutActivityEnabled

            text: i18n("Keyboard layout changes")
        }

        PlasmaCheckBox {
            id: notificationActivityEnabled

            text: i18n("Notifications")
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
            Kirigami.FormData.label: i18n("Notifications")
        }

        SecondsBox {
            id: notificationPopupDurationSeconds

            Kirigami.FormData.label: i18n("Open by itself for:")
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

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Control center")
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
            text: i18n("To arrange the tiles, double-click the island and then click the pencil.")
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

    component SecondsBox: PlasmaSpinBox {
        from: 2
        to: 15
        textFromValue: (value, locale) => i18np("%1 second", "%1 seconds", value)
        valueFromText: (text, locale) => configPage.numberIn(text, from, to)
    }
}
