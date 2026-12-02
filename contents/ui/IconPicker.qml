import QtQuick
import QtQuick.Controls as QQC2
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami

// A button that shows an icon and lets you choose another one.
QQC2.Button {
    id: picker

    property string iconName
    property string fallbackIcon
    property string label: i18n("Choose icon")

    signal picked(string name)

    implicitWidth: Kirigami.Units.gridUnit * 2.5
    implicitHeight: implicitWidth
    icon.name: iconName || fallbackIcon
    icon.width: Kirigami.Units.iconSizes.smallMedium
    icon.height: Kirigami.Units.iconSizes.smallMedium
    display: QQC2.AbstractButton.IconOnly
    text: label
    Accessible.name: label
    QQC2.ToolTip.text: label
    QQC2.ToolTip.visible: hovered
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
    onClicked: dialog.open()

    KIconThemes.IconDialog {
        id: dialog

        onIconNameChanged: iconName => {
            if (iconName) {
                picker.picked(iconName);
            }
        }
    }
}
