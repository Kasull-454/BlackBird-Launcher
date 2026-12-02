import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "lib"

// A row of column 2: icon and name, or just the icon while it's collapsed.
T.AbstractButton {
    id: row

    property string source
    property color iconColor: Kirigami.Theme.highlightColor
    property bool compact: false
    property int verticalInset: 0
    // Not `checkable`: a click must not change a state that comes from the system
    property bool toggle: false
    property bool on: false

    implicitHeight: Metrics.rowHeight
    hoverEnabled: true
    focusPolicy: Qt.TabFocus
    Accessible.name: text
    Accessible.role: toggle ? Accessible.CheckBox : Accessible.Button
    Accessible.checkable: toggle
    Accessible.checked: on

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            row.click();
            event.accepted = true;
        } else {
            menu.handleKey(event);
        }
    }

    PC3.ToolTip.text: text
    PC3.ToolTip.visible: (hovered || visualFocus) && (compact || label.truncated)
    PC3.ToolTip.delay: Kirigami.Units.toolTipDelay

    background: Item {
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: row.verticalInset
            anchors.bottomMargin: row.verticalInset
            radius: Metrics.controlRadius
            color: row.down || row.on ? menu.selectionColor
                : row.hovered ? menu.hoverColor : "transparent"
            border.width: row.activeFocus ? 2 : 0
            border.color: Kirigami.Theme.highlightColor
        }
    }

    contentItem: Item {
        Kirigami.Icon {
            id: icon

            x: row.compact ? Math.round((parent.width - width) / 2) : Metrics.px(8)
            anchors.verticalCenter: parent.verticalCenter
            width: Metrics.symbolicIcon
            height: Metrics.symbolicIcon
            roundToIconSize: false
            source: row.source
            isMask: row.source.endsWith("-symbolic")
            color: isMask ? row.iconColor : "transparent"
        }

        Text {
            id: label

            visible: !row.compact
            anchors.left: icon.right
            anchors.leftMargin: Metrics.px(10)
            anchors.right: parent.right
            anchors.rightMargin: Metrics.px(4)
            anchors.verticalCenter: parent.verticalCenter
            text: row.text
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Kirigami.Theme.textColor
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Metrics.nameFont
        }
    }
}
