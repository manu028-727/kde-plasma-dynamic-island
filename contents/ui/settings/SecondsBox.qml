import QtQuick

NumberBox {
    from: 2
    to: 15
    textFromValue: (value, locale) => i18np("%1 second", "%1 seconds", value)
}
