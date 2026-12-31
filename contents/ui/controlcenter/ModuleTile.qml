import QtQuick
import "../theme"

// What is inside a card. The ids are the ones in ModuleRegistry.js.
Loader {
    id: tile

    required property var app
    required property string moduleId
    // Not in the grid, but a view of its own.
    property bool opened: false
    readonly property var components: ({
        "userPower": userPower,
        "volume": volume,
        "brightness": brightness,
        "wifiDevices": network,
        "bluetoothDiscovery": bluetoothDevices,
        "microphone": microphone,
        "soundOutput": outputs,
        "appVolumes": appVolumes,
        "doNotDisturb": quiet,
        "notifications": notifications,
        "batteryStatus": battery,
        "powerMode": powerMode,
        "appearanceMode": appearanceMode,
        "theme": globalTheme,
        "media": media,
        "kdeConnect": kdeConnect,
        "plainTimer": plainTimer,
        "settings": settings
    })

    // The gear in the corner of a tile.
    function settingsAction(page, text) {
        return [{
            "glyph": "settings",
            "text": text,
            "run": () => app.session.openSettings(page)
        }];
    }

    // For the menu of a right click. The tile for the user has one of its own.
    readonly property var actions: item?.menuActions ?? item?.actions ?? []

    sourceComponent: components[moduleId] ?? null
    onLoaded: {
        if (item.kind !== undefined)
            item.kind = Qt.binding(() => tile.app.layout.names[tile.moduleId]);

        if (item.openList !== undefined) {
            item.moduleId = moduleId;
            item.opened = opened;
        }

    }

    Component {
        id: userPower

        UserPowerTile {
            app: tile.app
        }
    }

    Component {
        id: volume

        SliderTile {
            readonly property var audio: app.audio

            app: tile.app
            mark: 100
            symbolAction: actions[0]
            title: i18n("Volume")
            glyph: audio.muted || audio.percent <= 0 ? "speaker-off" : audio.percent < 45 ? "speaker-low" : "speaker"
            valueText: !audio.available ? i18n("No output") : audio.muted ? i18n("Muted") : i18nc("a percentage", "%1%", audio.percent)
            value: audio.percent
            maximum: audio.maximum
            dimmed: audio.muted
            sliderEnabled: audio.available
            actions: [
                {
                    "glyph": audio.muted ? "speaker" : "speaker-off",
                    "text": audio.muted ? i18n("Unmute") : i18n("Mute"),
                    "run": () => audio.toggleMute()
                },
                {
                    "glyph": "settings",
                    "text": i18n("Audio settings"),
                    "run": () => app.session.openSettings("audio")
                }
            ]
            onMoved: (value) => audio.setPercent(value)
        }
    }

    Component {
        id: brightness

        SliderTile {
            readonly property var control: app.brightness

            app: tile.app
            title: i18n("Brightness")
            glyph: "brightness"
            valueText: control.available ? i18nc("a percentage", "%1%", control.percent) : i18n("Not adjustable")
            value: control.percent
            sliderEnabled: control.available
            actions: [
                {
                    "glyph": "keyboard",
                    "text": i18n("Toggle keyboard brightness"),
                    "run": () => control.toggleKeyboard()
                },
                {
                    "glyph": "display",
                    "text": i18n("Display settings"),
                    "run": () => app.session.openSettings("display")
                }
            ].slice(control.keyboardAvailable ? 0 : 1)
            onMoved: (value) => control.setPercent(value)
        }
    }

    Component {
        id: network

        NetworkTile {
            app: tile.app
        }
    }

    Component {
        id: bluetoothDevices

        BluetoothTile {
            app: tile.app
        }
    }

    Component {
        id: outputs

        OutputsTile {
            app: tile.app
        }
    }

    Component {
        id: appVolumes

        AppVolumesTile {
            app: tile.app
        }
    }

    Component {
        id: quiet

        QuietTile {
            app: tile.app
        }
    }

    Component {
        id: microphone

        SliderTile {
            readonly property var microphone: app.microphone

            app: tile.app
            symbolAction: actions[0]
            title: i18n("Microphone")
            glyph: microphone.muted ? "mic-off" : "mic"
            valueText: !microphone.available ? i18n("No microphone") : microphone.muted ? i18n("Muted") : i18nc("a percentage", "%1%", microphone.percent)
            value: microphone.percent
            dimmed: microphone.muted
            sliderEnabled: microphone.available
            actions: [
                {
                    "glyph": microphone.muted ? "mic" : "mic-off",
                    "text": microphone.muted ? i18n("Unmute") : i18n("Mute"),
                    "run": () => microphone.toggleMute()
                },
                {
                    "glyph": "settings",
                    "text": i18n("Audio settings"),
                    "run": () => app.session.openSettings("audio")
                }
            ]
            onMoved: (value) => microphone.setPercent(value)
        }
    }

    Component {
        id: notifications

        NotificationsTile {
            app: tile.app
        }
    }

    Component {
        id: battery

        BatteryTile {
            app: tile.app
        }
    }

    Component {
        id: powerMode

        ButtonTile {
            readonly property var power: app.power

            app: tile.app
            glyph: power.profileGlyph
            title: power.profileTitle
            subtitle: i18n("Power mode")
            subtitleShort: i18n("Power")
            active: power.profile.length > 0 && power.profile !== "balanced"
            accent: power.profile === "performance" ? Theme.sand : Theme.mint
            detail: power.profiles.length > 1 ? i18n("Click to change") : ""
            choices: power.profiles.length < 2 ? [] : power.profiles.map((name) => ({
                "glyph": power.glyphOf(name),
                "text": power.titleOf(name),
                "checked": name === power.profile,
                "accent": accent,
                "run": () => power.useProfile(name)
            }))
            actions: tile.settingsAction("power", i18n("Power settings"))
            onTriggered: power.cycleProfile()
        }
    }

    Component {
        id: appearanceMode

        ButtonTile {
            readonly property var control: app.brightness

            app: tile.app
            glyph: !control.darkModeAvailable ? "contrast" : control.dark ? "moon" : "brightness"
            title: !control.darkModeAvailable ? i18n("Appearance") : control.dark ? i18n("Dark") : i18n("Light")
            subtitle: control.darkModeAvailable ? i18n("Appearance") : i18n("Open settings")
            active: control.dark
            toggles: control.darkModeAvailable
            onTriggered: control.darkModeAvailable ? control.toggleDark() : app.session.openSettings("appearance")
        }
    }

    Component {
        id: globalTheme

        ButtonTile {
            app: tile.app
            glyph: "palette"
            title: i18n("Theme")
            subtitle: i18n("Global themes")
            onTriggered: app.session.openSettings("appearance")
        }
    }

    Component {
        id: media

        MediaTile {
            media: tile.app.media
        }
    }

    Component {
        id: kdeConnect

        KdeConnectTile {
            app: tile.app
        }
    }

    Component {
        id: plainTimer

        TimerTile {
            app: tile.app
        }
    }

    Component {
        id: settings

        ButtonTile {
            function page(name, glyph, text) {
                return {
                    "glyph": glyph,
                    "text": text,
                    "run": () => app.session.openSettings(name)
                };
            }

            app: tile.app
            glyph: "settings"
            title: i18n("Settings")
            subtitle: i18n("System")
            // The pages that are wanted most, and the island's own.
            choices: [
                page("display", "display", i18n("Display settings")),
                page("audio", "speaker", i18n("Audio settings")),
                page("network", "network", i18n("Network settings")),
                page("bluetooth", "bluetooth", i18n("Bluetooth settings")),
                page("appearance", "palette", i18n("Appearance")),
                page("power", "gauge", i18n("Power settings")),
                page("notifications", "bell", i18n("Notification settings")),
                {
                    "glyph": "island",
                    "text": i18n("Settings of the island"),
                    "run": () => app.openSettings()
                }
            ]
            onTriggered: app.session.openSettings("all")
        }
    }
}
