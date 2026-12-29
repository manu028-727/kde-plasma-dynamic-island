import QtQuick
import QtQuick.Controls as QQC2
import QtTest

Item {
    id: testRoot

    width: 700
    height: 600

    // Plasma normally provides these to every applet component.
    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    function i18np(singular, plural, count) {
        return i18n(count === 1 ? singular : plural, count);
    }

    TestCase {
        name: "ConfigPage"
        when: windowShown

        property Item page

        function initTestCase() {
            const component = Qt.createComponent("../contents/ui/configGeneral.qml");
            compare(component.errorString(), "");
            page = component.createObject(testRoot, {
                "width": 700,
                "height": 600
            });
            verify(page);
        }

        function fields(item, found) {
            if (item instanceof QQC2.CheckBox || item instanceof QQC2.Slider || item instanceof QQC2.SpinBox)
                found.push(item);

            Array.from(item.children).forEach((child) => fields(child, found));
            return found;
        }

        // Otherwise a screen reader only says "spin button".
        function test_everyFieldHasAName() {
            const names = fields(page, []).map((field) => field.Accessible.name);
            compare(names.filter((name) => name.trim().length === 0), []);
            verify(names.length >= 20, names.length);
            verify(names.includes("Text size"));
            verify(names.includes("Pictures: Show them"));
        }
    }
}
