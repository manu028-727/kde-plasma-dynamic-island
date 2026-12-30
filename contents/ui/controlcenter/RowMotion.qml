import QtQuick
import "../theme"

// Makes the rows of a list move. The rows themselves stay when the list changes, and with them
// the keyboard; only what is in them goes to another one. So each row starts from where its
// content has just been, and slides to its own place. New ones fade in.
QtObject {
    id: motion

    // The rows, in a column.
    property Repeater rows: null
    // What is in the list, by a name that stays the same, and which part of it the rows show.
    property var ids: []
    property int first: 0
    property int capacity: 0
    // From one row to the next.
    property real pitch: 0
    // The model for the rows. It only gets longer or shorter at its end: with a number as the
    // model, all of them would be built again whenever it changes.
    readonly property ListModel places: ListModel {
    }
    readonly property var shown: ids.slice(first, first + capacity)

    property var before: []
    property int firstBefore: 0
    property bool settled: false

    onShownChanged: {
        fit();
        const old = before;
        const sameNames = old.length === shown.length && old.every((id, i) => id === shown[i]);
        const turned = first !== firstBefore;
        before = shown;
        firstBefore = first;
        // The next page of the list is something else, not a movement.
        if (sameNames || turned || !settled || !Theme.animated || !rows)
            return ;

        for (let i = 0; i < shown.length; ++i)
            begin(i, old.indexOf(shown[i]));

    }
    Component.onCompleted: {
        fit();
        before = shown;
        Qt.callLater(() => settled = true);
    }

    function fit() {
        while (places.count > shown.length)
            places.remove(places.count - 1);
        while (places.count < shown.length)
            places.append({ "place": places.count });
    }

    // was: in which row it has been, or less than 0 if it is new.
    function begin(index, was) {
        const row = rows.itemAt(index);
        if (!row)
            return ;

        const slide = slideOf(row);
        slide.stop();
        row.opacity = 1;
        if (was < 0)
            slide.appear();
        else if (was !== index)
            slide.from((was - index) * pitch);
    }

    // One that is going, before it is taken out of the list. Then does what is to be done.
    function leave(index, then) {
        const row = rows?.itemAt(index);
        if (!row || !Theme.animated) {
            then?.();
            return ;
        }
        slideOf(row).leave(then);
    }

    function slideOf(row) {
        for (let i = 0; i < row.transform.length; ++i) {
            if (row.transform[i] instanceof RowSlide)
                return row.transform[i];

        }
        const slide = slideComponent.createObject(row, { "row": row });
        row.transform = [slide];
        return slide;
    }

    readonly property Component slideComponent: Component {
        RowSlide {
        }
    }
}
