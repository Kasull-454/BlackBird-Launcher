import QtQuick
import org.kde.kirigami as Kirigami
import "lib"

// Favorites and session controls: column 1, or a bar along the bottom.
Rectangle {
    id: rail

    property bool horizontal: false
    property int slots: launcher.sessionModel.length
    // Where the dragged app would land, -1 while nothing is over the rail
    property int dropIndex: -1

    readonly property int step: Metrics.rowHeight + Metrics.rowSpacing
    readonly property var favorites: launcher.favorites

    color: Qt.alpha(menu.railColor, menu.surfaceOpacity)
    radius: Metrics.railRadius

    // The buttons in keyboard order
    function buttons() {
        const list = [];
        for (let i = 0; i < favoriteList.count; ++i) {
            list.push(favoriteList.itemAtIndex(i));
        }
        const session = horizontal ? sessionRow : sessionStack;
        for (let i = 0; i < session.count; ++i) {
            list.push(session.buttonAt(i));
        }
        return list.filter(button => button && button.enabled);
    }

    // `position` is in this item's coordinates
    function dragOver(position, fromIndex) {
        if (!contains(position)) {
            dropIndex = -1;
            return;
        }
        const p = mapToItem(favoriteList, position.x, position.y);
        const along = horizontal ? p.x + favoriteList.contentX : p.y + favoriteList.contentY;
        // A new app can go in any gap; moving one swaps it with the others
        const last = fromIndex >= 0 ? favoriteList.count - 1 : favoriteList.count;
        const at = fromIndex >= 0 ? Math.floor(along / step) : Math.round(along / step);
        dropIndex = Math.max(0, Math.min(at, last));
    }

    ListView {
        id: favoriteList

        anchors {
            left: parent.left
            top: parent.top
            right: rail.horizontal ? sessionRow.left : parent.right
            bottom: rail.horizontal ? parent.bottom : sessionStack.top
            leftMargin: rail.horizontal ? Metrics.stackPadding : (rail.width - Metrics.rowHeight) / 2
            rightMargin: rail.horizontal ? Metrics.stackPadding : (rail.width - Metrics.rowHeight) / 2
            topMargin: rail.horizontal ? (rail.height - Metrics.rowHeight) / 2 : Metrics.stackPadding
            bottomMargin: rail.horizontal ? (rail.height - Metrics.rowHeight) / 2 : Metrics.stackPadding
        }
        orientation: rail.horizontal ? ListView.Horizontal : ListView.Vertical
        spacing: Metrics.rowSpacing
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // Dragging with the mouse moves a favorite, it doesn't scroll
        acceptedButtons: Qt.NoButton
        interactive: rail.horizontal ? contentWidth > width : contentHeight > height
        // All of them have to exist, for the keyboard
        cacheBuffer: 10000
        model: rail.favorites
        activeFocusOnTab: false
        Accessible.role: Accessible.List
        Accessible.name: i18n("Favorites")

        delegate: IconButton {
            id: favorite

            required property int index
            required property var model

            readonly property var info: ({
                appId: launcher.appId(model.favoriteId),
                favoriteId: model.favoriteId,
                source: "favorites",
                row: index,
                icon: model.decoration
            })

            width: Metrics.rowHeight
            height: Metrics.rowHeight
            text: model.display || ""
            source: model.decoration
            symbolic: false
            iconSize: Metrics.favoriteIcon
            opacity: menu.dragging && menu.dragInfo.source === "favorites" && menu.dragInfo.row === index ? 0.4 : 1
            onActiveFocusChanged: {
                if (activeFocus) {
                    favoriteList.positionViewAtIndex(index, ListView.Contain);
                }
            }
            onClicked: {
                menu.closeRequested();
                launcher.favorites.trigger(index, "", null);
            }
            onContextRequested: position => menu.openItemMenu(favorite, position, info)

            DragSource {
                info: favorite.info
            }
        }

        WheelHandler {
            // Plain vertical wheels have to scroll the horizontal bar too
            enabled: rail.horizontal && favoriteList.interactive
            orientation: Qt.Vertical
            onWheel: event => {
                favoriteList.contentX = Math.max(favoriteList.originX, Math.min(
                    favoriteList.contentX - event.angleDelta.y / 120 * rail.step,
                    favoriteList.originX + favoriteList.contentWidth - favoriteList.width));
            }
        }
    }

    Rectangle {
        // Where the dragged app will be
        readonly property bool inserting: menu.dragging && menu.dragInfo.source !== "favorites"
        readonly property real along: rail.dropIndex * rail.step
            - (rail.horizontal ? favoriteList.contentX : favoriteList.contentY)
            - (inserting ? Metrics.rowSpacing / 2 + 1 : 0)

        visible: rail.dropIndex >= 0
        x: favoriteList.x + (rail.horizontal ? along : 0)
        y: favoriteList.y + (rail.horizontal ? 0 : along)
        width: inserting && rail.horizontal ? 2 : Metrics.rowHeight
        height: inserting && !rail.horizontal ? 2 : Metrics.rowHeight
        radius: inserting ? 1 : Metrics.controlRadius
        color: inserting ? Kirigami.Theme.highlightColor : "transparent"
        border.width: inserting ? 0 : 2
        border.color: Kirigami.Theme.highlightColor
    }

    ButtonStack {
        id: sessionStack

        visible: !rail.horizontal && slots > 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: Metrics.rowHeight
        dividerWidth: Metrics.px(28)
        slots: rail.slots
        model: rail.horizontal ? [] : launcher.sessionModel
        delegate: SessionButton {}
    }

    Row {
        id: sessionRow

        readonly property int count: sessionRepeater.count

        function buttonAt(index) {
            return sessionRepeater.itemAt(index);
        }

        visible: rail.horizontal && count > 0
        anchors.right: parent.right
        anchors.rightMargin: Metrics.stackPadding
        anchors.verticalCenter: parent.verticalCenter
        width: visible ? implicitWidth : 0
        spacing: Metrics.rowSpacing

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: Metrics.px(28)
            color: menu.separatorColor
        }

        Repeater {
            id: sessionRepeater

            model: rail.horizontal ? launcher.sessionModel : []
            delegate: SessionButton {}
        }
    }
}
