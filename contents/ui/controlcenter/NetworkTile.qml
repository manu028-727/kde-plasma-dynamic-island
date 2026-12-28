import QtQuick

// The connection in use. Everything else is in the system's network settings.
ButtonTile {
    id: tile

    readonly property var overview: app.network.overview

    glyph: overview.glyph
    title: overview.summary
    subtitle: overview.signal >= 0 ? overview.title + " " + overview.signal + "%" : overview.title
    detail: overview.address || overview.detailLine
    active: overview.connected
    actions: [
        {
            "glyph": "refresh",
            "text": i18n("Refresh network status"),
            "enabled": enabled,
            "run": () => app.network.refresh()
        },
        {
            "glyph": "settings",
            "text": i18n("Network settings"),
            "enabled": enabled,
            "run": () => app.session.openSettings("network")
        }
    ]
    Accessible.description: overview.title + ". " + overview.detail
    onTriggered: app.session.openSettings("network")
}
