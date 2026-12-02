import QtQuick
import org.kde.kirigami as Kirigami
import "lib"

IconButton {
    required property var modelData

    width: Metrics.rowHeight
    height: Metrics.rowHeight
    text: modelData.name
    source: modelData.icon
    iconSize: Metrics.symbolicIcon
    iconColor: modelData.id === "shutdown" ? Kirigami.Theme.negativeTextColor : menu.mutedText
    enabled: launcher.session[modelData.can]
    onClicked: {
        menu.closeRequested();
        launcher.runSession(modelData.id);
    }
}
