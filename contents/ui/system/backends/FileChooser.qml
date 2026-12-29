import QtQuick
import QtQuick.Dialogs

// The desktop's own dialog for choosing files.
QtObject {
    id: chooser

    signal chosen(var urls)

    function open(title) {
        dialog.title = title;
        dialog.open();
    }

    readonly property FileDialog dialog: FileDialog {
        fileMode: FileDialog.OpenFiles
        onAccepted: chooser.chosen(selectedFiles.map(String))
    }
}
