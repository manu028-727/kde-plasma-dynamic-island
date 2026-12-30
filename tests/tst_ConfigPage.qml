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

        function pageOf(name) {
            const component = Qt.createComponent("../contents/ui/settings/" + name + ".qml");
            compare(component.errorString(), "");
            const page = createTemporaryObject(component, testRoot, {
                "width": 700,
                "height": 600
            });
            verify(page);
            return page;
        }

        function fields(item, found) {
            if (item instanceof QQC2.CheckBox || item instanceof QQC2.RadioButton || item instanceof QQC2.Slider || item instanceof QQC2.ComboBox || item instanceof QQC2.SpinBox)
                found.push(item);

            Array.from(item.children).forEach((child) => fields(child, found));
            return found;
        }

        function test_pages_data() {
            return [
                {
                    "tag": "IslandPage",
                    "some": ["Position: Lock it"]
                },
                {
                    "tag": "LooksPage",
                    "some": ["Text size", "The island's own blue", "Music: Take the colour of the cover while there is a song"]
                },
                {
                    "tag": "PillPage",
                    "some": ["Is always black", "On the left", "Show: Music and videos", "It may show: Music and videos", "Switch off: Plasma's pop-ups for volume and brightness"]
                },
                {
                    "tag": "NotificationsPage",
                    "some": ["Pictures: Show them", "Show: Notifications"]
                },
                {
                    "tag": "TilesPage",
                    "some": ["Title: Show it above the tiles", "Focus"]
                }
            ];
        }

        // Otherwise a screen reader only says "spin button".
        function test_pages(data) {
            const names = fields(pageOf(data.tag), []).map((field) => field.Accessible.name);
            compare(names.filter((name) => name.trim().length === 0), []);
            data.some.forEach((name) => verify(names.includes(name), name + " in " + names.join(", ")));
        }

        // Four ways, from two settings. The old one stays what it was.
        function test_idle() {
            const page = pageOf("PillPage");
            const radio = (text) => fields(page, []).find((field) => field.text === text);
            // Also with something in it that nobody knows.
            page.cfg_idleMode = "nonsense";
            verify(radio("Is black, and shows what you choose below while the pointer is on it").checked);
            page.cfg_idleMode = "show";
            verify(radio("Always shows it").checked);
            radio("Is always black").click();
            compare([page.cfg_idleMode, page.cfg_hideWhenIdle], ["black", false]);
            radio("Is out of sight until something happens").click();
            compare([page.cfg_idleMode, page.cfg_hideWhenIdle], ["black", true]);
            verify(!radio("Is always black").checked);
            page.cfg_hideWhenIdle = false;
            verify(radio("Is always black").checked);
        }

        function test_accent() {
            const page = pageOf("LooksPage");
            const radio = (text) => fields(page, []).find((field) => field.text === text);
            page.cfg_accentSource = "plasma";
            verify(radio("The accent colour of the desktop").checked);
            radio("This one:").click();
            compare(page.cfg_accentSource, "custom");
            verify(!radio("The accent colour of the desktop").checked);
            // From outside, also after a click.
            page.cfg_accentSource = "island";
            verify(radio("The island's own blue").checked && !radio("This one:").checked);
        }
    }
}
