import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid
import "lib"

// An app or a search result, as a row or as a cell of the grid.
T.ItemDelegate {
    id: delegate

    required property var info
    required property bool selected
    // "app" (50 px), "result" (54 px), "small" (46 px) or "grid"
    required property string style

    readonly property bool grid: style === "grid"
    readonly property bool small: style === "small"
    readonly property int iconSize: grid ? Metrics.px(48) : small ? Metrics.px(20) : style === "result" ? Metrics.px(36) : Metrics.px(34)

    hoverEnabled: true
    // The icon moves when the pointer arrives, not when the list scrolls under it
    onHoveredChanged: {
        if (hovered && !menu.dragging && !menu.scrolling) {
            motion.play();
        }
    }
    // The keyboard selection moves with the search field focused, like in a combo box
    focusPolicy: Qt.NoFocus
    text: info.title
    Accessible.role: Accessible.ListItem
    Accessible.name: text
    Accessible.description: info.subtitle
    Accessible.selectable: true
    Accessible.selected: selected

    PC3.ToolTip.text: info.subtitle ? info.title + "\n" + info.subtitle : info.title
    PC3.ToolTip.visible: hovered && !menu.dragging && (name.truncated || description.truncated)
    PC3.ToolTip.delay: Kirigami.Units.toolTipDelay

    background: Rectangle {
        radius: Metrics.controlRadius
        color: delegate.selected || delegate.down ? menu.selectionColor
            : delegate.hovered ? menu.hoverColor : "transparent"
    }

    contentItem: Item {
        Kirigami.Icon {
            id: icon

            x: delegate.grid ? Math.round((parent.width - width) / 2)
                : delegate.style === "app" ? Metrics.px(10) : Metrics.px(12)
            y: delegate.grid ? Metrics.px(8) : Math.round((parent.height - height) / 2)
            width: delegate.iconSize
            height: delegate.iconSize
            roundToIconSize: false
            source: delegate.info.icon
            fallback: "application-x-executable"
        }

        IconMotion {
            id: motion

            target: icon
            kind: Plasmoid.configuration.iconAnimation ?? 1
        }

        Connections {
            target: menu

            function onIconsAnimationRequested() {
                motion.play();
            }
        }

        Column {
            anchors.left: delegate.grid ? parent.left : icon.right
            anchors.leftMargin: delegate.grid ? Metrics.px(4) : Metrics.px(12)
            anchors.right: delegate.grid ? parent.right : badge.left
            anchors.rightMargin: delegate.grid ? Metrics.px(4) : Metrics.px(12)
            y: delegate.grid ? icon.y + icon.height + Metrics.px(6) : Math.round((parent.height - height) / 2)

            Text {
                id: name

                width: parent.width
                text: delegate.text
                textFormat: Text.PlainText
                elide: Text.ElideRight
                horizontalAlignment: delegate.grid ? Text.AlignHCenter : Text.AlignLeft
                color: Kirigami.Theme.textColor
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: delegate.grid ? Metrics.descriptionFont : Metrics.nameFont
                font.weight: delegate.small ? Font.Normal : Font.Medium
            }

            Text {
                id: description

                visible: !delegate.grid && text.length > 0
                width: parent.width
                text: delegate.info.subtitle
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: menu.mutedText
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: Metrics.descriptionFont
            }
        }

        Text {
            id: badge

            visible: !delegate.grid
            anchors.right: parent.right
            anchors.rightMargin: text ? Metrics.px(12) : 0
            anchors.verticalCenter: parent.verticalCenter
            text: delegate.grid ? "" : delegate.info.badge || ""
            textFormat: Text.PlainText
            color: menu.mutedText
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Metrics.titleFont
        }
    }
}
