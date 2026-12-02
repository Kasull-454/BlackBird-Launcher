import QtQuick

// Makes its parent an app that can be dragged onto the favorites.
DragHandler {
    id: handler

    property var info

    target: null
    enabled: !!info && !!info.favoriteId
    acceptedButtons: Qt.LeftButton
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
    onActiveChanged: {
        if (active) {
            menu.startDrag(info, centroid.scenePosition);
        } else {
            menu.finishDrag();
        }
    }
    onCentroidChanged: {
        if (active) {
            menu.moveDrag(centroid.scenePosition);
        }
    }
    onCanceled: menu.cancelDrag()
}
