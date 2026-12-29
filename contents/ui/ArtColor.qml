import QtQuick
import "system/AccentColor.js" as AccentColor

// Reads the accent colour of a picture, on this thread and from a tiny copy of it.
//
// Kirigami.ImageColors would do this too, but on other threads, and it could crash Plasma
// when players replaced the picture while it was being read. That finding, and using a canvas
// instead, is from KDE Dynamic Island by Eslam Mohamed (GPL-2.0-or-later,
// https://github.com/eslam733/kde-dynamic-island).
Canvas {
    id: reader

    property string source: ""
    property string held: ""

    // Transparent if there is no picture, or no colour in it.
    signal picked(color accent)

    width: 24
    height: 24
    // It is only painted while it is part of a visible window.
    opacity: 0.004
    renderTarget: Canvas.Image
    renderStrategy: Canvas.Immediate
    onSourceChanged: {
        // Players reuse file names, so the old picture must not be kept.
        if (held.length > 0)
            unloadImage(held);

        held = source;
        if (source.length === 0)
            picked("transparent");
        else if (isImageLoaded(source))
            requestPaint();
        else
            load();
    }
    Component.onCompleted: {
        if (source.length > 0 && !isImageLoaded(source))
            load();

    }

    // One that has been here before is there at once, and then nothing tells.
    function load() {
        loadImage(source);
        if (isImageLoaded(source))
            requestPaint();

    }

    onImageLoaded: {
        if (isImageError(source))
            picked("transparent");
        else
            requestPaint();
    }
    onPaint: {
        if (source.length === 0 || !isImageLoaded(source))
            return ;

        const context = getContext("2d");
        context.clearRect(0, 0, width, height);
        context.drawImage(source, 0, 0, width, height);
        const accent = AccentColor.pick(context.getImageData(0, 0, width, height).data);
        picked(accent ? Qt.hsla(accent.h, accent.s, accent.l, 1) : "transparent");
    }
}
