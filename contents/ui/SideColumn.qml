import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "../code/color.js" as ColorTools
import "lib"

// Column 2: folders and quick actions
Item {
    id: side

    property bool compact: false
    property int slots: launcher.quickActions.length

    function buttons() {
        const list = [collapseButton];
        for (let i = 0; i < folderList.count; ++i) {
            list.push(folderList.itemAtIndex(i));
        }
        for (let i = 0; i < actionStack.count; ++i) {
            list.push(actionStack.buttonAt(i));
        }
        return list.filter(button => button && button.enabled);
    }

    Text {
        visible: !side.compact
        anchors.left: parent.left
        anchors.leftMargin: Metrics.px(8)
        anchors.right: collapseButton.left
        anchors.verticalCenter: collapseButton.verticalCenter
        text: i18nc("Title of the list of folders", "Folders")
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: menu.mutedText
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Metrics.titleFont
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1
        Accessible.role: Accessible.Heading
        Accessible.name: text
    }

    IconButton {
        id: collapseButton

        // It looks 32 px big, but 40 px of it can be clicked
        anchors.right: parent.right
        anchors.rightMargin: side.compact ? (side.width - width) / 2 : 0
        anchors.top: parent.top
        anchors.topMargin: -Metrics.px(3)
        visualInset: Metrics.px(4)
        iconSize: Metrics.px(16)
        text: side.compact ? i18n("Expand Column") : i18n("Collapse Column")
        source: side.compact ? "go-next-symbolic" : "go-previous-symbolic"
        onClicked: Plasmoid.configuration.columnMode = side.compact ? 0 : 1
    }

    ListView {
        id: folderList

        anchors {
            left: parent.left
            right: parent.right
            top: collapseButton.bottom
            bottom: actionStack.top
            bottomMargin: Metrics.rowSpacing
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        acceptedButtons: Qt.NoButton
        interactive: contentHeight > height
        cacheBuffer: 10000
        activeFocusOnTab: false
        model: launcher.folders
        Accessible.role: Accessible.List
        Accessible.name: i18nc("Title of the list of folders", "Folders")

        delegate: SideRow {
            required property int index
            required property var modelData

            width: ListView.view.width
            height: Metrics.folderRowHeight + 2 * verticalInset
            verticalInset: Metrics.folderRowInset
            compact: side.compact
            text: modelData.name
            source: modelData.icon || "folder-symbolic"
            onActiveFocusChanged: {
                if (activeFocus) {
                    folderList.positionViewAtIndex(index, ListView.Contain);
                }
            }
            onClicked: {
                menu.closeRequested();
                Qt.openUrlExternally(modelData.url);
            }
        }
    }

    ButtonStack {
        id: actionStack

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        dividerWidth: width - 2 * Metrics.px(8)
        slots: side.slots
        model: launcher.quickActions
        delegate: SideRow {
            required property var modelData

            width: side.width
            height: Metrics.rowHeight
            compact: side.compact
            text: modelData.name
            source: modelData.icon
            iconColor: ColorTools.mix(Kirigami.Theme.positiveTextColor, Kirigami.Theme.textColor, 0.3)
            toggle: modelData.type === "dnd"
            on: modelData.type === "dnd" && launcher.doNotDisturb
            onClicked: {
                if (modelData.type !== "dnd" && modelData.type !== "theme") {
                    menu.closeRequested();
                }
                launcher.runAction(modelData);
            }
        }
    }
}
