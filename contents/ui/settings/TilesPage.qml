import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import ".."

KCM.SimpleKCM {
    id: page

    property int cfg_controlCenterMaxPercent
    property alias cfg_controlCenterTitle: controlCenterTitle.checked
    property string cfg_controlCenterLayoutJson: ""
    property alias cfg_focusMinutes: focusMinutes.value
    property alias cfg_breakMinutes: breakMinutes.value
    property alias cfg_timerSoundEnabled: timerSoundEnabled.checked

    Kirigami.FormLayout {
        PlasmaSlider {
            Kirigami.FormData.label: i18n("Height, at most:")
            from: 40
            to: 100
            stepSize: 5
            value: page.cfg_controlCenterMaxPercent
            onValueChanged: page.cfg_controlCenterMaxPercent = Math.round(value)
        }

        Hint {
            text: i18n("Of the screen. The control center is as high as its tiles, and scrolls if that is more.")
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
            enabled: page.cfg_controlCenterLayoutJson.length > 0
            onClicked: page.cfg_controlCenterLayoutJson = ""
        }

        Hint {
            text: i18n("To arrange the tiles or choose a preset, double-click the island to open the control center, then right-click a tile and choose Edit tiles.")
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
    }
}
