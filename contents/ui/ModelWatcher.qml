import QtQuick

// Says when anything in a model changes, once for changes that come together.
Item {
    id: watcher

    property var model: null

    signal changed()

    onModelChanged: timer.start()

    Timer {
        id: timer

        interval: 30
        onTriggered: watcher.changed()
    }

    Connections {
        target: watcher.model

        function onRowsInserted() { timer.start(); }
        function onRowsRemoved() { timer.start(); }
        function onRowsMoved() { timer.start(); }
        function onDataChanged() { timer.start(); }
        function onLayoutChanged() { timer.start(); }
        function onModelReset() { timer.start(); }
    }
}
