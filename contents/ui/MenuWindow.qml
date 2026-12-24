import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "../code/logic.js" as Logic
import "lib"

PlasmaCore.Dialog {
    id: window

    // The item in the panel
    required property Item anchorItem
    // When it was last hidden, to tell a click that closes it from one that opens it
    property double hiddenAt: 0

    readonly property string edge: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge: return "top";
        case PlasmaCore.Types.BottomEdge: return "bottom";
        case PlasmaCore.Types.LeftEdge: return "left";
        case PlasmaCore.Types.RightEdge: return "right";
        }
        return "";
    }

    function geometry() {
        const screen = launcher.screenGeometry;
        const free = launcher.availableScreenRect;
        const available = {
            // availableScreenRect is relative to its screen
            x: screen.x + free.x, y: screen.y + free.y, width: free.width, height: free.height,
            screenX: screen.x, screenWidth: screen.width
        };
        const corner = anchorItem.mapToGlobal(0, 0);
        const icon = { x: corner.x, y: corner.y, width: anchorItem.width, height: anchorItem.height };
        return Logic.place(Plasmoid.configuration.launcherPosition, edge,
            Metrics.px(Plasmoid.configuration.popupWidth), Metrics.px(Plasmoid.configuration.popupHeight),
            icon, available, Metrics.panelGap - Metrics.outerMargin);
    }

    function applyGeometry() {
        const g = geometry();
        view.width = g.width;
        view.height = g.height;
        x = g.x;
        y = g.y;
    }

    function open() {
        launcher.refresh();
        view.reset();
        applyGeometry();
        visible = true;
        // The compositor only takes the position of a window that's there
        applyGeometry();
        requestActivate();
        view.forceActiveFocus();
        view.opened();
    }

    function close() {
        visible = false;
    }

    function toggle() {
        if (visible) {
            close();
        } else {
            open();
        }
    }

    objectName: "popupWindow"
    flags: Qt.WindowStaysOnTopHint
    location: PlasmaCore.Types.Floating
    backgroundHints: PlasmaCore.Dialog.NoBackground
    hideOnWindowDeactivate: true

    onVisibleChanged: {
        if (!visible) {
            hiddenAt = Date.now();
            view.reset();
        }
    }
    onWidthChanged: if (visible) Qt.callLater(applyGeometry)
    onHeightChanged: if (visible) Qt.callLater(applyGeometry)

    // The blur behind the panel comes from the plugin, when it's installed:
    // without it (kpackagetool6 alone) the menu is the same, unblurred.
    property QtObject blur: null

    Component.onCompleted: {
        try {
            blur = Qt.createQmlObject("import org.moissanite.blackbird.private\nBlurBehind {}", window, "BlurBehind");
        } catch (error) {
            return;
        }
        blur.window = window;
        blur.enabled = Qt.binding(() => view.surfaceOpacity < 1 && Plasmoid.configuration.backgroundBlur !== false);
        blur.rect = Qt.binding(() => Qt.rect(Metrics.outerMargin, Metrics.outerMargin,
            window.width - 2 * Metrics.outerMargin, window.height - 2 * Metrics.outerMargin));
        blur.radius = Qt.binding(() => Metrics.popupRadius);
    }

    mainItem: MenuView {
        id: view

        onCloseRequested: window.close()
    }
}
