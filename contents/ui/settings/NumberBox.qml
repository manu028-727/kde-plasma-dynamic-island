import QtQuick
import ".."

// A number that can also be typed, with a word after it.
PlasmaSpinBox {
    function numberIn(text, from, to) {
        const number = parseInt(text);
        return isFinite(number) ? Math.max(from, Math.min(to, number)) : from;
    }

    valueFromText: (text, locale) => numberIn(text, from, to)
}
