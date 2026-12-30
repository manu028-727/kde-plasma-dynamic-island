import QtQuick

NumberBox {
    from: 1
    editable: true
    textFromValue: (value, locale) => i18np("%1 minute", "%1 minutes", value)
}
