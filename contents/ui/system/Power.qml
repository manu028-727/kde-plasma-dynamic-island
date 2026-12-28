import QtQuick

// The battery and the power profile.
Item {
    id: power

    readonly property bool hasBattery: battery.item?.hasInternalBatteries ?? false
    readonly property bool pluggedIn: battery.item?.pluggedIn ?? false
    readonly property int percent: battery.item?.percent ?? 0
    readonly property bool low: hasBattery && percent <= 20
    readonly property string text: hasBattery ? percent + "%" : pluggedIn ? i18n("AC") : i18n("Power")

    readonly property string description: !hasBattery ? "" : pluggedIn ? i18n("Battery %1%, charging", percent) : i18n("Battery %1%", percent)

    readonly property var profiles: profileControl.item?.profiles ?? []
    readonly property string profile: profileControl.item?.activeProfile ?? ""
    readonly property string profileGlyph: profile === "performance" ? "gauge-high" : profile === "power-saver" ? "leaf" : "gauge"
    readonly property string profileTitle: profile === "performance" ? i18n("Performance") : profile === "power-saver" ? i18n("Saver") : i18n("Balanced")

    function cycleProfile() {
        if (profiles.length > 0)
            profileControl.item.setProfile(profiles[(Math.max(0, profiles.indexOf(profile)) + 1) % profiles.length]);
    }

    Optional {
        id: battery

        backend: "Battery"
    }

    Optional {
        id: profileControl

        backend: "PowerProfiles"
    }
}
