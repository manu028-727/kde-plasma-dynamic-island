import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import ".."
import "../system"

KCM.SimpleKCM {
    id: page

    property int cfg_islandSizePercent
    property int cfg_textSizePercent
    property int cfg_transparencyPercent
    property string cfg_accentSource
    property color cfg_accentColor
    property alias cfg_accentFromMusic: accentFromMusic.checked

    // Not bindings, because a click or the picker would end them.
    onCfg_accentSourceChanged: (cfg_accentSource === "plasma" ? desktops : cfg_accentSource === "custom" ? own : islands).checked = true
    onCfg_accentColorChanged: {
        if (picker.item)
            picker.item.color = cfg_accentColor;

    }

    Kirigami.FormLayout {
        PlasmaSlider {
            Kirigami.FormData.label: i18n("Size:")
            from: 75
            to: 150
            stepSize: 5
            value: page.cfg_islandSizePercent
            onValueChanged: page.cfg_islandSizePercent = Math.round(value)
        }

        PlasmaSlider {
            Kirigami.FormData.label: i18n("Text size:")
            from: 80
            to: 130
            stepSize: 5
            value: page.cfg_textSizePercent
            onValueChanged: page.cfg_textSizePercent = Math.round(value)
        }

        PlasmaSlider {
            Kirigami.FormData.label: i18n("Transparency:")
            from: 0
            to: 50
            stepSize: 5
            value: page.cfg_transparencyPercent
            onValueChanged: page.cfg_transparencyPercent = Math.round(value)
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Accent colour")
        }

        AccentPreview {
            wanted: page.cfg_accentSource === "plasma" ? desktop.color : page.cfg_accentSource === "custom" ? page.cfg_accentColor : "#26b8ff"
        }

        PlasmaRadioButton {
            id: islands

            Kirigami.FormData.label: i18n("Accent:")
            QQC2.ButtonGroup.group: sources
            text: i18n("The island's own blue")
            onToggled: page.cfg_accentSource = "island"
        }

        PlasmaRadioButton {
            id: desktops

            QQC2.ButtonGroup.group: sources
            text: i18n("The accent colour of the desktop")
            onToggled: page.cfg_accentSource = "plasma"
        }

        RowLayout {
            PlasmaRadioButton {
                id: own

                QQC2.ButtonGroup.group: sources
                text: i18n("This one:")
                onToggled: page.cfg_accentSource = "custom"
            }

            // From KDE's own controls. Without them, the other colours still work.
            Loader {
                id: picker

                enabled: own.checked
                source: "ColorPicker.qml"
                onLoaded: item.color = page.cfg_accentColor
            }

            Connections {
                function onColorChanged() {
                    if (!Qt.colorEqual(page.cfg_accentColor, picker.item.color))
                        page.cfg_accentColor = picker.item.color;

                }

                target: picker.item
            }
        }

        Hint {
            text: i18n("A colour that is too dark to be read on black is made lighter. Yellow and red go on meaning attention and trouble, so batteries and progress bars turn white if your colour is one of these.")
        }

        PlasmaCheckBox {
            id: accentFromMusic

            Kirigami.FormData.label: i18n("Music:")
            text: i18n("Take the colour of the cover while there is a song")
        }

        QQC2.ButtonGroup {
            id: sources
        }

        DesktopAccent {
            id: desktop

            commands: Commands {
            }
        }
    }
}
