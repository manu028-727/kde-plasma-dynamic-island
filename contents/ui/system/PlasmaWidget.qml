import QtQuick

// Whether Plasma's own notification widget is on one of the screens. If it is, it ends the
// notifications, plays their sounds and so on. If not, the island has to do that.
//
// A widget can't look at the others, but Plasma's layout scripts can. This one only reads, and
// takes about a millisecond.
QtObject {
    id: widget

    // Plasma's object for all panels and desktops.
    property var corona: null
    // Without an answer, the island doesn't interfere.
    property bool missing: false
    property double checkedAt: 0

    // The tray keeps its widgets in its own settings; before Plasma 6.3 it was a desktop of its
    // own. Panels of a screen that isn't connected stay, but do nothing.
    readonly property string script: `
        var count = 0, own = 0;
        function look(place) {
            place.widgets().forEach(function (widget) {
                note(widget.type);
                widget.currentConfigGroup = ["Applets"];
                String(widget.configGroups).split(",").forEach(function (id) {
                    if (id) {
                        widget.currentConfigGroup = ["Applets", id];
                        note(widget.readConfig("plugin"));
                    }
                });
                widget.currentConfigGroup = [];
                var tray = desktopById(parseInt(widget.readConfig("SystrayContainmentId")) || -1);
                if (tray)
                    look(tray);
            });
        }
        function note(type) {
            if (/\\.notifications$/.test(type))
                count++;
            if (type === "com.manu028.dynamicisland")
                own++;
        }
        panels().concat(desktops()).filter(function (place) {
            return place.screen >= 0 && place.screen < screenCount;
        }).forEach(look);
        print(own + " " + count);`

    function check() {
        if (Date.now() - checkedAt < 3000)
            return ;

        checkedAt = Date.now();
        let answer = "";
        try {
            answer = String(corona?.evaluateScript(script) ?? "").trim();
        } catch (error) {
            console.info("Dynamic Island: Plasma doesn't say which widgets there are:", error);
        }
        const counts = answer.split(" ").map(Number);
        // It has to find at least the island itself, or it hasn't seen much.
        missing = counts.length === 2 && counts[0] > 0 && counts[1] === 0;
    }
}
