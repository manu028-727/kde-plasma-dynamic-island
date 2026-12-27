import QtQuick
import "../theme"

// What is inside a card. The ids are the ones in ModuleRegistry.js.
Loader {
    id: tile

    required property var app
    required property string moduleId
    readonly property var components: ({
        "userPower": userPower,
        "volume": volume,
        "brightness": brightness,
        "wifi": wifi,
        "wifiDevices": wifiDevices,
        "bluetooth": bluetooth,
        "bluetoothDiscovery": bluetoothDiscovery,
        "notifications": notifications,
        "batteryStatus": batteryStatus,
        "batteryPercent": batteryPercent,
        "powerMode": powerMode,
        "appearanceMode": appearanceMode,
        "theme": theme,
        "media": media,
        "kdeConnect": kdeConnect,
        "settings": settings
    })

    sourceComponent: components[moduleId] ?? null

    Component {
        id: userPower

        UserPowerTile {
            app: tile.app
        }
    }

    Component {
        id: volume

        ControlSliderTile {
            readonly property var audio: app.audio

            app: tile.app
            title: i18n("Volume")
            iconName: audio.muted || audio.percent <= 0 ? "audio-volume-muted" : audio.percent < 45 ? "audio-volume-low" : "audio-volume-high"
            valueText: audio.muted ? i18n("Muted") : audio.percent + "%"
            value: audio.percent
            toValue: audio.maximum
            accent: Theme.blue
            sliderEnabled: audio.available
            actionIconName: audio.muted ? "audio-volume-high" : "audio-volume-muted"
            actionTooltip: audio.muted ? i18n("Unmute") : i18n("Mute")
            secondaryActionIconName: "settings"
            secondaryActionTooltip: i18n("Audio settings")
            onActionTriggered: audio.toggleMute()
            onSecondaryActionTriggered: app.session.openSettings("audio")
            onMoved: (value) => audio.setPercent(value)
        }
    }

    Component {
        id: brightness

        ControlSliderTile {
            readonly property var control: app.brightness

            app: tile.app
            title: i18n("Brightness")
            iconName: value <= 1 ? "brightness-low" : value < 55 ? "brightness-medium" : "brightness-high"
            valueText: control.available ? control.percent + "%" : "--"
            value: control.percent
            accent: Theme.yellow
            sliderEnabled: control.available
            actionIconName: "video-display"
            actionTooltip: i18n("Display settings")
            secondaryActionIconName: control.keyboardAvailable ? "input-keyboard" : ""
            secondaryActionTooltip: i18n("Toggle keyboard brightness")
            onActionTriggered: app.session.openSettings("display")
            onSecondaryActionTriggered: control.toggleKeyboard()
            onMoved: (value) => control.setPercent(value)
        }
    }

    Component {
        id: wifi

        SimpleModuleTile {
            readonly property var network: app.network

            app: tile.app
            iconName: network.wifiEnabled ? "network-wireless-on" : "network-wireless-off"
            title: i18n("Wi-Fi")
            subtitle: network.overview.wifiSummary
            active: network.wifiEnabled
            available: network.wifiAvailable
            accent: Theme.strongBlue
            progress: Math.max(0, network.overview.wifiSignal)
            detailText: !network.wifiAvailable ? i18n("Unavailable") : network.wifiEnabled ? i18n("On") : i18n("Off")
            footerText: !network.wifiAvailable ? i18n("No adapter") : network.wifiEnabled ? i18n("Click to turn off") : i18n("Click to turn on")
            actionIconName: "settings"
            onActionTriggered: app.session.openSettings("network")
            onTriggered: network.wifiAvailable ? network.toggleWifi() : app.session.openSettings("network")
        }
    }

    Component {
        id: wifiDevices

        NetworkListTile {
            app: tile.app
        }
    }

    Component {
        id: bluetooth

        SimpleModuleTile {
            readonly property var adapter: app.bluetooth

            app: tile.app
            iconName: "preferences-system-bluetooth"
            title: i18n("Bluetooth")
            subtitle: adapter.summary
            active: adapter.powered && adapter.available
            available: adapter.available
            accent: Theme.strongBlue
            detailText: adapter.detail
            footerText: !adapter.available ? i18n("Open settings") : adapter.powered ? i18n("Click to turn off") : i18n("Click to turn on")
            actionIconName: "settings"
            onActionTriggered: app.session.openSettings("bluetooth")
            onTriggered: adapter.available ? adapter.togglePower() : app.session.openSettings("bluetooth")
        }
    }

    Component {
        id: bluetoothDiscovery

        SimpleModuleTile {
            readonly property var adapter: app.bluetooth

            app: tile.app
            iconName: "preferences-system-bluetooth"
            title: adapter.devices.length > 0 ? i18n("Connected") : i18n("Discover")
            subtitle: adapter.summary
            active: adapter.powered && adapter.available
            available: adapter.available
            accent: Theme.blue
            detailText: adapter.detail
            footerText: adapter.available ? i18n("Open Bluetooth") : i18n("Open settings")
            onTriggered: app.session.openSettings("bluetooth")
        }
    }

    Component {
        id: notifications

        NotificationsTile {
            app: tile.app
        }
    }

    Component {
        id: batteryStatus

        SimpleModuleTile {
            readonly property var power: app.power

            app: tile.app
            iconName: power.pluggedIn ? "battery-charging" : "battery"
            title: !power.hasBattery ? i18n("Power") : power.pluggedIn ? i18n("Charging") : i18n("Battery")
            subtitle: power.hasBattery ? power.text : i18n("Desktop")
            active: power.pluggedIn
            accent: power.low ? Theme.red : Theme.green
            progress: power.hasBattery ? power.percent : 100
            detailText: power.text
            footerText: !power.hasBattery ? i18n("AC power") : power.pluggedIn ? i18n("Plugged in") : i18n("Discharging")
            actionIconName: "settings"
            onActionTriggered: app.session.openSettings("power")
        }
    }

    Component {
        id: batteryPercent

        SimpleModuleTile {
            readonly property var power: app.power

            app: tile.app
            iconName: power.pluggedIn ? "battery-charging" : "battery"
            title: power.text
            subtitle: !power.hasBattery ? i18n("Power") : power.pluggedIn ? i18n("Charging") : i18n("Remaining")
            active: power.pluggedIn
            accent: power.low ? Theme.red : Theme.green
            progress: power.hasBattery ? power.percent : 100
            detailText: power.pluggedIn ? i18n("Charging") : i18n("Power")
            actionIconName: "settings"
            onActionTriggered: app.session.openSettings("power")
        }
    }

    Component {
        id: powerMode

        SimpleModuleTile {
            readonly property var power: app.power

            app: tile.app
            iconName: power.profileIcon
            title: power.profileTitle
            subtitle: i18n("Power mode")
            active: true
            accent: Theme.yellow
            detailText: power.profiles.length > 1 ? i18n("Click to cycle") : i18n("Current profile")
            footerText: power.profileTitle
            actionIconName: "settings"
            onActionTriggered: app.session.openSettings("power")
            onTriggered: power.cycleProfile()
        }
    }

    Component {
        id: appearanceMode

        SimpleModuleTile {
            readonly property var control: app.brightness

            app: tile.app
            iconName: "preferences-desktop-theme"
            title: !control.darkModeAvailable ? i18n("Appearance") : control.dark ? i18n("Dark") : i18n("Light")
            subtitle: control.darkModeAvailable ? i18n("Appearance") : i18n("Global themes")
            active: control.dark
            accent: Theme.purple
            detailText: i18n("Desktop color scheme")
            footerText: control.darkModeAvailable ? i18n("Click to switch") : i18n("Open settings")
            onTriggered: control.darkModeAvailable ? control.toggleDark() : app.session.openSettings("appearance")
        }
    }

    Component {
        id: theme

        SimpleModuleTile {
            app: tile.app
            iconName: "preferences-desktop-theme-global"
            title: i18n("Theme")
            subtitle: i18n("Global themes")
            accent: Theme.purple
            detailText: i18n("Open KDE themes")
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
        id: settings

        SimpleModuleTile {
            app: tile.app
            iconName: "systemsettings"
            title: i18n("Settings")
            subtitle: i18n("System")
            accent: Theme.focus
            detailText: i18n("Open System Settings")
            onTriggered: app.session.openSettings("all")
        }
    }
}
