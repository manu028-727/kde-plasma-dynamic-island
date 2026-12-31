import QtQuick
import "ActivityChoice.js" as Choice

// Decides which of the providers the island shows. The idle one is always active.
QtObject {
    id: controller

    property list<ActivityProvider> providers

    // Two at once: one in the pill and one in the bubble.
    property bool sharing: false
    property var allowed: (key) => true
    // Pushed aside, until it is over or has something new.
    property string hiddenKey: ""
    // The pair that the user has turned around.
    property string swapped: ""
    readonly property var chosen: {
        const all = [];
        for (let i = 0; i < providers.length; ++i)
            all.push(providers[i]);
        return Choice.choose(all, {
            "enabled": sharing,
            "allowed": allowed,
            "hidden": hiddenKey,
            "swapped": swapped
        });
    }
    // In the pill, and in the bubble, "" if there is none.
    readonly property ActivityProvider currentProvider: providerByKey(chosen.pill)
    readonly property string currentKey: currentProvider?.key ?? "idle"
    readonly property string bubbleKey: chosen.bubble
    // The one that shares the island with it. Something short may have taken its place.
    readonly property string partnerKey: chosen.partner
    readonly property bool hiddenIsActive: hiddenKey !== "" && isActive(hiddenKey)

    onHiddenIsActiveChanged: {
        if (!hiddenIsActive)
            hiddenKey = "";

    }
    // Later: what is chosen depends on it.
    onBubbleKeyChanged: Qt.callLater(forgetSwap)

    function forgetSwap() {
        if (bubbleKey === "")
            swapped = "";

    }

    function swap() {
        if (bubbleKey === "")
            return ;

        const pair = Choice.pairOf(bubbleKey, partnerKey);
        swapped = swapped === pair ? "" : pair;
    }

    // Something is going on, and not only the pointer on an idle pill.
    readonly property bool busy: currentKey !== "idle" && currentKey !== "glance"
    readonly property string title: currentProvider?.title ?? ""
    readonly property string subtitle: currentProvider?.subtitle ?? ""

    function providerByKey(key) {
        for (let i = 0; i < providers.length; ++i) {
            if (providers[i] && providers[i].key === key)
                return providers[i];

        }
        return null;
    }

    function isActive(key) {
        return providerByKey(key)?.active ?? false;
    }

    function priorityOf(key) {
        return providerByKey(key)?.priority ?? 0;
    }

    // Whether it says by itself when it has been open for long enough.
    function keepsTime(key) {
        return providerByKey(key)?.keepsTime ?? false;
    }

    function autoCloseMsOf(key) {
        return Math.max(1000, providerByKey(key)?.autoCloseMs ?? 3000);
    }
}
