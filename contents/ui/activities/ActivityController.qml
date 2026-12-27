import QtQuick

// Decides which of the providers the island shows. The idle one is always active.
QtObject {
    id: controller

    property list<ActivityProvider> providers

    readonly property var currentProvider: highestPriorityProvider()
    readonly property string currentKey: currentProvider ? currentProvider.key : "idle"
    readonly property bool busy: currentKey !== "idle"
    readonly property string title: currentProvider ? currentProvider.title : ""
    readonly property string subtitle: currentProvider ? currentProvider.subtitle : ""

    function highestPriorityProvider() {
        let selected = null;
        for (let i = 0; i < providers.length; ++i) {
            const candidate = providers[i];
            if (candidate && candidate.active && (!selected || candidate.priority > selected.priority))
                selected = candidate;

        }
        return selected;
    }

    // The requested provider if it is active, else the current one. "auto" is the current one.
    function providerFor(key) {
        for (let i = 0; i < providers.length; ++i) {
            const provider = providers[i];
            if (provider && provider.key === key && provider.active)
                return provider;

        }
        return currentProvider;
    }

    function keyFor(key) {
        return providerFor(key)?.key ?? "idle";
    }

    function priorityFor(key) {
        return providerFor(key)?.priority ?? 0;
    }

    function visualComponentFor(key) {
        return providerFor(key)?.visualComponent ?? null;
    }

    function compactComponentFor(key) {
        return providerFor(key)?.compactComponent ?? null;
    }

    function expandedComponentFor(key) {
        return providerFor(key)?.expandedComponent ?? null;
    }

    function autoCloseMsFor(key) {
        return Math.max(1000, providerFor(key)?.autoCloseMs ?? 3000);
    }
}
