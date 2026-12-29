.pragma library

// What KDE Connect says a device is: "phone", "tablet", "desktop", "laptop" or "tv".

function glyph(type) {
    if (type === "desktop" || type === "tv")
        return "display";

    return type === "laptop" || type === "tablet" ? type : "phone";
}

// KDE Connect only runs there while somebody uses it, at least on an iPhone.
function isMobile(type) {
    return type !== "desktop" && type !== "laptop" && type !== "tv";
}
