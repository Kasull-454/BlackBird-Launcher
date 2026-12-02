import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Move up, move down and remove, for a row of an editable list.
RowLayout {
    id: tools

    property int index
    property int count

    signal move(int to)
    signal removed()

    spacing: 0

    component Tool: QQC2.ToolButton {
        display: QQC2.AbstractButton.IconOnly
        Accessible.name: text
        QQC2.ToolTip.text: text
        QQC2.ToolTip.visible: hovered
        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
    }

    Tool {
        icon.name: "go-up"
        text: i18n("Move up")
        enabled: tools.index > 0
        onClicked: tools.move(tools.index - 1)
    }
    Tool {
        icon.name: "go-down"
        text: i18n("Move down")
        enabled: tools.index < tools.count - 1
        onClicked: tools.move(tools.index + 1)
    }
    Tool {
        icon.name: "edit-delete-remove"
        text: i18n("Remove")
        onClicked: tools.removed()
    }
}
