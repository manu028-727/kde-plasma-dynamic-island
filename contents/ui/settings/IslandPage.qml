import QtQuick
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import ".."

KCM.SimpleKCM {
    id: page

    property alias cfg_positionLocked: positionLocked.checked
    property alias cfg_hideInFullScreen: hideInFullScreen.checked
    property alias cfg_dropToSendEnabled: dropToSendEnabled.checked

    Kirigami.FormLayout {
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
            id: dropToSendEnabled

            Kirigami.FormData.label: i18n("Drag and drop:")
            text: i18n("Send what is dropped on the island")
        }

        Hint {
            text: i18n("Hold files, a link or text over the island, and it asks for the device. That is for phones and computers that are connected through KDE Connect.")
        }
    }
}
