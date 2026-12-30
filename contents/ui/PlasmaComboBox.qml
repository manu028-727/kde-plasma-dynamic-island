import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// A choice from { text, value }.
QQC2.ComboBox {
    id: box

    // What a screen reader calls it.
    property string spokenName: Kirigami.FormData.label
    // The value, which may also come from outside.
    property string chosen: ""

    signal picked(string value)

    function follow() {
        currentIndex = model.findIndex((one) => one.value === chosen);
    }

    font.family: Kirigami.Theme.defaultFont.family
    font.styleName: ""
    Accessible.name: spokenName.replace(/\s*:$/, "")
    textRole: "text"
    valueRole: "value"
    // Scrolling the page must not change what is under the pointer.
    wheelEnabled: false
    onChosenChanged: follow()
    Component.onCompleted: follow()
    onActivated: picked(currentValue)
}
