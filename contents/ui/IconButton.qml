import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "lib"

// A button that only shows an icon. `menu` is the MenuView it lives in.
T.AbstractButton {
    id: button

    property var source
    property int iconSize: Metrics.symbolicIcon
    property bool symbolic: true
    property color iconColor: menu.mutedText
    property color fillColor: "transparent"
    property int radius: Metrics.controlRadius
    // Distance between the clickable area and what is painted
    property int visualInset: 0

    signal contextRequested(point position)

    implicitWidth: Metrics.rowHeight
    implicitHeight: Metrics.rowHeight
    hoverEnabled: true
    focusPolicy: Qt.TabFocus
    Accessible.name: text
    Accessible.role: Accessible.Button

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            button.click();
            event.accepted = true;
        } else if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && event.modifiers & Qt.ShiftModifier)) {
            button.contextRequested(Qt.point(button.width / 2, button.height / 2));
            event.accepted = true;
        } else {
            menu.handleKey(event);
        }
    }

    PC3.ToolTip.text: text
    PC3.ToolTip.visible: (hovered || visualFocus) && !menu.dragging && text.length > 0
    PC3.ToolTip.delay: Kirigami.Units.toolTipDelay

    background: Item {
        Rectangle {
            anchors.fill: parent
            anchors.margins: button.visualInset
            radius: button.radius
            color: button.down || button.checked ? menu.selectionColor
                : button.hovered ? menu.hoverColor : button.fillColor
            border.width: button.activeFocus ? 2 : 0
            border.color: Kirigami.Theme.highlightColor
        }
    }

    contentItem: Item {
        Kirigami.Icon {
            anchors.centerIn: parent
            width: button.iconSize
            height: button.iconSize
            roundToIconSize: false
            source: button.source
            isMask: button.symbolic
            color: button.symbolic ? button.iconColor : "transparent"
            opacity: button.enabled ? 1 : 0.4
        }
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: eventPoint => button.contextRequested(eventPoint.position)
    }
}
