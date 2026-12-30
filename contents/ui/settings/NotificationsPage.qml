import QtQuick
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import ".."

KCM.SimpleKCM {
    id: page

    property alias cfg_notificationActivityEnabled: notificationActivityEnabled.checked
    property alias cfg_notificationPopupDurationSeconds: notificationPopupDurationSeconds.value
    property alias cfg_notificationBodyLineLimit: notificationBodyLineLimit.value
    property alias cfg_notificationBodyCharacterLimit: notificationBodyCharacterLimit.value
    property alias cfg_notificationShowImages: notificationShowImages.checked
    property alias cfg_unreadDotEnabled: unreadDotEnabled.checked
    property alias cfg_replaceNotificationPopups: replaceNotificationPopups.checked

    Kirigami.FormLayout {
        PlasmaCheckBox {
            id: notificationActivityEnabled

            Kirigami.FormData.label: i18n("Show:")
            text: i18n("Notifications")
        }

        SecondsBox {
            id: notificationPopupDurationSeconds

            Kirigami.FormData.label: i18n("Open by itself for:")
            spokenName: i18n("Notifications") + ": " + Kirigami.FormData.label
            enabled: notificationActivityEnabled.checked
        }

        NumberBox {
            id: notificationBodyLineLimit

            Kirigami.FormData.label: i18n("Text, at most:")
            enabled: notificationActivityEnabled.checked
            from: 1
            to: 6
            textFromValue: (value, locale) => i18np("%1 line", "%1 lines", value)
        }

        NumberBox {
            id: notificationBodyCharacterLimit

            spokenName: notificationBodyLineLimit.spokenName
            enabled: notificationActivityEnabled.checked
            from: 40
            to: 1000
            stepSize: 20
            editable: true
            textFromValue: (value, locale) => i18np("%1 character", "%1 characters", value)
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

        Hint {
            text: i18n("Everything is put back when you untick this or remove the widget.")
        }
    }
}
