import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// The icon in the panel. It owns the menu, which is a window of its own.
T.AbstractButton {
    id: compact

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool horizontal: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    property bool openOnClick: true

    property MenuWindow window: MenuWindow {
        anchorItem: compact
    }

    Layout.minimumWidth: horizontal ? height : Kirigami.Units.iconSizes.small
    Layout.minimumHeight: vertical ? width : Kirigami.Units.iconSizes.small
    Layout.preferredWidth: horizontal ? height : -1
    Layout.preferredHeight: vertical ? width : -1

    hoverEnabled: true
    text: Plasmoid.title
    Accessible.name: text
    Accessible.role: Accessible.Button

    // Pressing the icon may already have closed the menu, by taking its focus
    onPressed: openOnClick = !window.visible && Date.now() - window.hiddenAt > 200
    onClicked: {
        if (openOnClick) {
            window.open();
        } else {
            window.close();
        }
    }

    contentItem: Kirigami.Icon {
        source: Plasmoid.icon
        active: compact.hovered
    }

    Connections {
        target: Plasmoid

        // The Meta key, or the widget's own shortcut
        function onActivated() {
            compact.window.toggle();
        }
    }

    Binding {
        target: Plasmoid
        property: "status"
        // Keeps a panel that hides on screen while the menu is open
        value: compact.window.visible ? PlasmaCore.Types.RequiresAttentionStatus : PlasmaCore.Types.PassiveStatus
    }
}
