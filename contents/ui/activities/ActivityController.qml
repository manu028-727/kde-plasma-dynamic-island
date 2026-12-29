import QtQuick

// Decides which of the providers the island shows. The idle one is always active.
QtObject {
    id: controller

    property list<ActivityProvider> providers

    readonly property ActivityProvider currentProvider: highestPriorityProvider()
    readonly property string currentKey: currentProvider?.key ?? "idle"
    readonly property bool busy: currentKey !== "idle"
    readonly property string title: currentProvider?.title ?? ""
    readonly property string subtitle: currentProvider?.subtitle ?? ""

    function highestPriorityProvider() {
        let selected = null;
        for (let i = 0; i < providers.length; ++i) {
            const candidate = providers[i];
            if (candidate && candidate.active && (!selected || candidate.priority > selected.priority))
                selected = candidate;

        }
        return selected;
    }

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
