import QtQuick
import "lib"

// A divider followed by rows of buttons. The session controls and the quick
// actions are both one of these, anchored to the bottom, so they line up.
Item {
    id: stack

    property alias model: repeater.model
    property alias delegate: repeater.delegate
    // Rows to make room for: the same number on both sides keeps the dividers level
    property int slots: repeater.count
    property int dividerWidth: width

    function buttonAt(index) {
        return repeater.itemAt(index);
    }

    readonly property int count: repeater.count

    visible: slots > 0
    height: slots > 0 ? 1 + Metrics.rowSpacing + slots * Metrics.rowHeight
        + (slots - 1) * Metrics.rowSpacing + Metrics.stackPadding : 0

    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: stack.dividerWidth
        height: 1
        color: menu.separatorColor
    }

    Column {
        anchors.fill: parent
        anchors.topMargin: 1 + Metrics.rowSpacing
        spacing: Metrics.rowSpacing

        Repeater {
            id: repeater
        }
    }
}
