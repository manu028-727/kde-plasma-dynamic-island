import QtQuick

// The battery and the power profile.
Item {
    id: power

    required property Clock clock

    readonly property bool hasBattery: battery.item?.hasInternalBatteries ?? false
    readonly property bool pluggedIn: battery.item?.pluggedIn ?? false
    readonly property int percent: battery.item?.percent ?? 0
    readonly property bool low: hasBattery && percent <= 20
    readonly property string text: hasBattery ? i18nc("a percentage", "%1%", percent) : pluggedIn ? i18n("AC") : i18n("Power")

    // Until it is empty, or full. 0 while nobody knows.
    readonly property real remaining: hasBattery ? battery.item.smoothedRemainingMsec ?? battery.item.remainingMsec ?? 0 : 0
    readonly property string remainingTime: remaining < 60000 ? "" : clock.duration(remaining)
    readonly property string remainingText: remainingTime === "" ? "" : pluggedIn ? i18nc("the battery, %1 is a time like 3 h 20 min", "Full in %1", remainingTime) : i18nc("the battery, %1 is a time like 3 h 20 min", "%1 left", remainingTime)

    readonly property string description: !hasBattery ? "" : pluggedIn ? i18n("Battery %1%, charging", percent) : i18n("Battery %1%", percent)

    readonly property var profiles: profileControl.item?.profiles ?? []
    readonly property string profile: profileControl.item?.activeProfile ?? ""
    readonly property string profileGlyph: glyphOf(profile)
    readonly property string profileTitle: titleOf(profile)

    function glyphOf(name) {
        return name === "performance" ? "gauge-high" : name === "power-saver" ? "leaf" : "gauge";
    }

    function titleOf(name) {
        return name === "performance" ? i18n("Performance") : name === "power-saver" ? i18n("Saver") : i18n("Balanced");
    }

    function useProfile(name) {
        profileControl.item?.setProfile(name);
    }

    function cycleProfile() {
        if (profiles.length > 0)
            useProfile(profiles[(Math.max(0, profiles.indexOf(profile)) + 1) % profiles.length]);
    }

    // The mouse, the keyboard and others, as the system knows them:
    // { name, type, percent, charging }
    property var peripherals: []

    function readPeripherals() {
        const all = [];
        for (let i = 0; i < others.count; ++i) {
            const one = others.objectAt(i);
            if (one && !one.ofComputer && one.percent >= 0)
                all.push({
                    "name": one.name,
                    "type": one.type,
                    "percent": one.percent,
                    "charging": one.charging
                });

        }
        peripherals = all;
    }

    Instantiator {
        id: others

        model: battery.item

        delegate: QtObject {
            required property var model
            readonly property bool ofComputer: model.IsPowerSupply ?? true
            readonly property string name: model.PrettyName ?? ""
            readonly property string type: model.Type ?? ""
            readonly property int percent: model.Percent ?? -1
            // 1 is charging, and 3 is full and still plugged in.
            readonly property bool charging: model.ChargeState === 1
            readonly property string all: [ofComputer, name, type, percent, charging].join("|")

            onAllChanged: Qt.callLater(power.readPeripherals)
        }

        onObjectAdded: Qt.callLater(power.readPeripherals)
        onObjectRemoved: Qt.callLater(power.readPeripherals)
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
