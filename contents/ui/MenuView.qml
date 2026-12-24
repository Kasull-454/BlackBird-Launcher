import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid
import "../code/color.js" as ColorTools
import "../code/logic.js" as Logic
import "../code/tools.js" as Tools
import "lib"

FocusScope {
    id: menu

    signal closeRequested()
    // Every app icon on screen plays its animation once (on open)
    signal iconsAnimationRequested()

    readonly property bool scrolling: pane.scrolling

    readonly property string query: searchField.text
    readonly property bool searching: query.trim().length > 0
    // "t:htop" or ":kate": run, not searched
    readonly property var command: Plasmoid.configuration.searchCommands !== false ? Logic.parseCommand(query) : null
    readonly property bool bottomRail: Plasmoid.configuration.railPosition === 1
    readonly property int columnMode: Plasmoid.configuration.columnMode

    // Everything comes from the color scheme, and the muted ones are checked for contrast
    readonly property color backgroundColor: Kirigami.Theme.backgroundColor
    readonly property bool dark: ColorTools.luminance(backgroundColor) < 0.2
    readonly property color selectionColor: ColorTools.tint(backgroundColor, Kirigami.Theme.highlightColor, Kirigami.Theme.textColor, 0.32)
    readonly property color hoverColor: ColorTools.mix(backgroundColor, selectionColor, 0.5)
    readonly property color railColor: Qt.darker(backgroundColor, dark ? 1.18 : 1.05)
    readonly property color separatorColor: ColorTools.mix(backgroundColor, Kirigami.Theme.textColor, 0.15)
    readonly property color mutedText: ColorTools.muted(Kirigami.Theme.textColor, backgroundColor,
        [backgroundColor, selectionColor, railColor, fieldColor])
    readonly property color fieldColor: Qt.darker(backgroundColor, dark ? 1.28 : 1.03)
    // The background's opacity (the setting). Text, icons and the selection stay opaque.
    readonly property real surfaceOpacity: Math.max(0.3, Math.min(1, (Plasmoid.configuration.backgroundOpacity ?? 100) / 100))

    property bool dragging: false
    property var dragInfo: ({})

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window

    focus: true

    function opened() {
        if (Plasmoid.configuration.animateOnOpen) {
            openAnimationTimer.restart();
        }
    }

    // Once the window is on screen and the rows are there
    Timer {
        id: openAnimationTimer

        interval: 120
        onTriggered: menu.iconsAnimationRequested()
    }

    function reset() {
        cancelDrag();
        contextMenu.close();
        searchField.clear();
        launcher.results.queryString = "";
        pane.reset();
        searchField.forceActiveFocus();
    }

    // --- Keyboard -----------------------------------------------------------

    function zones() {
        const list = [[searchField], [viewButton], [logo].concat(rail.buttons())];
        if (side.visible) {
            list.push(side.buttons());
        }
        return list;
    }

    function cycleZone(step) {
        const list = zones().filter(zone => zone.length > 0);
        const now = list.findIndex(zone => zone.some(item => item.activeFocus));
        list[(Math.max(0, now) + step + list.length) % list.length][0].forceActiveFocus(Qt.TabFocusReason);
    }

    function stepInZone(step) {
        const zone = zones().find(candidate => candidate.some(item => item.activeFocus));
        if (!zone) {
            return;
        }
        const now = zone.findIndex(item => item.activeFocus);
        zone[Math.max(0, Math.min(now + step, zone.length - 1))].forceActiveFocus(Qt.TabFocusReason);
    }

    // Every focusable item sends its keys here
    function handleKey(event) {
        const inSearch = searchField.activeFocus;
        const inRail = !inSearch && rail.buttons().some(button => button.activeFocus);
        const control = event.modifiers & Qt.ControlModifier;
        event.accepted = true;

        if (control && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            const index = event.key - Qt.Key_1;
            if (index < launcher.favorites.count) {
                closeRequested();
                launcher.favorites.trigger(index, "", null);
            }
            return;
        }

        switch (event.key) {
        case Qt.Key_Escape:
            if (dragging) {
                cancelDrag();
            } else if (query.length > 0) {
                searchField.clear();
                searchField.forceActiveFocus();
            } else {
                closeRequested();
            }
            return;
        case Qt.Key_Tab:
        case Qt.Key_Backtab: {
            const step = event.key === Qt.Key_Backtab || event.modifiers & Qt.ShiftModifier ? -1 : 1;
            if (searching && inSearch) {
                pane.moveToGroup(step);
            } else {
                cycleZone(step);
            }
            return;
        }
        case Qt.Key_F6:
            // Reaches the columns during a search too, when Tab changes group
            cycleZone(event.modifiers & Qt.ShiftModifier ? -1 : 1);
            return;
        case Qt.Key_Up:
        case Qt.Key_Down: {
            const step = event.key === Qt.Key_Up ? -1 : 1;
            if (inSearch) {
                pane.moveVertically(step);
            } else {
                stepInZone(step);
            }
            return;
        }
        case Qt.Key_PageUp:
        case Qt.Key_PageDown:
            if (inSearch) {
                pane.moveVertically(event.key === Qt.Key_PageUp ? -8 : 8);
                return;
            }
            break;
        case Qt.Key_Left:
        case Qt.Key_Right: {
            const step = event.key === Qt.Key_Left ? -1 : 1;
            if (inSearch && pane.gridView && query.length === 0) {
                pane.moveHorizontally(step);
                return;
            }
            if (inRail && bottomRail) {
                stepInZone(step);
                return;
            }
            break;
        }
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (inSearch) {
                pane.openCurrent();
                return;
            }
            break;
        case Qt.Key_Menu:
            if (inSearch) {
                pane.openMenuForCurrent();
                return;
            }
            break;
        case Qt.Key_F10:
            if (inSearch && event.modifiers & Qt.ShiftModifier) {
                pane.openMenuForCurrent();
                return;
            }
            break;
        case Qt.Key_Backspace:
            if (!inSearch) {
                searchField.forceActiveFocus();
                searchField.remove(searchField.cursorPosition - 1, searchField.cursorPosition);
                return;
            }
            break;
        }

        // Typing goes to the search field wherever the focus is; Space presses buttons
        const printable = event.text.length > 0 && event.text.charCodeAt(0) > 32 && event.text.charCodeAt(0) !== 127;
        if (!inSearch && printable && !control && !(event.modifiers & (Qt.AltModifier | Qt.MetaModifier))) {
            searchField.forceActiveFocus();
            searchField.insert(searchField.cursorPosition, event.text);
            return;
        }
        event.accepted = false;
    }

    Keys.onPressed: event => handleKey(event)

    // --- Context menu -------------------------------------------------------

    function openItemMenu(visualParent, position, info) {
        let actions = launcher.actionsFor(info);
        if (info.appId) {
            actions = actions.concat(favoriteActions(info), mostUsedActions(info));
        }
        // No separator at the ends or next to another one
        actions = actions.filter((action, i) => action.type !== "separator"
            || (i > 0 && i < actions.length - 1 && actions[i - 1].type !== "separator"));
        if (!actions.length) {
            return;
        }
        contextMenu.info = info;
        contextMenu.visualParent = visualParent;
        contextMenu.actionList = actions;
        contextMenu.open(position.x, position.y);
    }

    function favoriteActions(info) {
        const list = [{ type: "separator" }].concat(
            Tools.createFavoriteActions(i18n, launcher.favorites, info.favoriteId) || []);
        // The same as dragging, for who can't or doesn't want to
        if (info.source === "favorites") {
            list.push({
                text: bottomRail ? i18n("Move Left") : i18n("Move Up"),
                icon: bottomRail ? "go-previous" : "go-up",
                actionId: "bb_move", actionArgument: -1, enabled: info.row > 0
            }, {
                text: bottomRail ? i18n("Move Right") : i18n("Move Down"),
                icon: bottomRail ? "go-next" : "go-down",
                actionId: "bb_move", actionArgument: 1, enabled: info.row < launcher.favorites.count - 1
            });
        }
        return list;
    }

    function mostUsedActions(info) {
        const isHidden = Array.from(Plasmoid.configuration.hiddenFromMostUsed).indexOf(info.appId) >= 0;
        return [{
            text: isHidden ? i18n("Show in \"Most Used\"") : i18n("Hide from \"Most Used\""),
            icon: isHidden ? "view-visible" : "view-hidden",
            actionId: "bb_hide", actionArgument: !isHidden
        }];
    }

    ActionMenu {
        id: contextMenu

        property var info: ({})

        function close() {
            // Its own `menu` property, not this view
            if (contextMenu.menu) {
                contextMenu.menu.close();
            }
        }

        onActionClicked: (actionId, actionArgument) => {
            if (actionId === "bb_move") {
                launcher.favorites.moveRow(info.row, info.row + actionArgument);
            } else if (actionId === "bb_hide") {
                launcher.hideFromMostUsed(info.appId, actionArgument);
            } else if (actionId.startsWith("_kicker_favorite_")) {
                Tools.handleFavoriteAction(actionId, actionArgument);
            } else if (launcher.triggerAction(info, actionId, actionArgument)) {
                closeRequested();
            }
        }
    }

    // --- Dragging apps to the favorites --------------------------------------

    function startDrag(info, position) {
        dragInfo = info;
        dragging = true;
        moveDrag(position);
    }

    function moveDrag(position) {
        if (!dragging) {
            return;
        }
        const p = menu.mapFromItem(null, position.x, position.y);
        ghost.x = p.x - ghost.width / 2;
        ghost.y = p.y - ghost.height / 2;
        // An app that's already a favorite can only be moved from the favorites
        if (dragInfo.source !== "favorites" && launcher.favoriteIds.indexOf(dragInfo.appId) >= 0) {
            return;
        }
        rail.dragOver(rail.mapFromItem(null, position.x, position.y),
            dragInfo.source === "favorites" ? dragInfo.row : -1);
    }

    function finishDrag() {
        if (dragging && rail.dropIndex >= 0) {
            if (dragInfo.source !== "favorites") {
                launcher.favorites.addFavorite(dragInfo.favoriteId, rail.dropIndex);
            } else if (rail.dropIndex !== dragInfo.row) {
                launcher.favorites.moveRow(dragInfo.row, rail.dropIndex);
            }
        }
        cancelDrag();
    }

    function cancelDrag() {
        dragging = false;
        rail.dropIndex = -1;
    }

    // --- Layout -------------------------------------------------------------

    Kirigami.ShadowedRectangle {
        id: panel

        anchors.fill: parent
        anchors.margins: Metrics.outerMargin
        radius: Metrics.popupRadius
        color: Qt.alpha(menu.backgroundColor, menu.surfaceOpacity)
        border.width: 1
        border.color: menu.separatorColor
        shadow.size: Metrics.outerMargin
        shadow.yOffset: 2
        shadow.color: Qt.alpha(Qt.darker(menu.backgroundColor, 6), 0.45)
    }

    Item {
        id: header

        anchors.top: panel.top
        anchors.left: panel.left
        anchors.right: panel.right
        anchors.topMargin: 1 + Metrics.padding
        anchors.leftMargin: 1 + Metrics.padding
        anchors.rightMargin: 1 + Metrics.padding
        height: Math.max(Metrics.searchHeight, logo.height)

        Item {
            id: logoColumn

            // As wide as column 1, which starts at the same x: the logo can't be off its axis
            width: Metrics.column1Width
            height: parent.height

            IconButton {
                id: logo

                readonly property bool square: Plasmoid.configuration.logoVariant === 1

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: square ? Metrics.px(48) : Metrics.column1Width
                height: square ? Metrics.px(48) : Metrics.searchHeight
                text: i18n("About This System")
                source: Plasmoid.configuration.logoIcon || "start-here-kde"
                symbolic: String(source).endsWith("-symbolic")
                iconColor: Kirigami.Theme.highlightColor
                iconSize: Metrics.logoIconSize
                fillColor: menu.selectionColor
                onClicked: {
                    if (Plasmoid.configuration.logoCommand) {
                        menu.closeRequested();
                        launcher.run(Plasmoid.configuration.logoCommand);
                    }
                }
            }
        }

        T.TextField {
            id: searchField

            anchors.left: logoColumn.right
            anchors.leftMargin: Metrics.headerSpacing
            anchors.right: viewButton.left
            anchors.rightMargin: Metrics.headerSpacing
            anchors.verticalCenter: parent.verticalCenter
            height: Metrics.searchHeight
            leftPadding: Metrics.px(16)
            rightPadding: Metrics.px(16)
            verticalAlignment: Text.AlignVCenter
            focus: true
            selectByMouse: true
            placeholderText: i18n("Search apps, files, settings…")
            placeholderTextColor: menu.mutedText
            color: Kirigami.Theme.textColor
            selectionColor: Kirigami.Theme.highlightColor
            selectedTextColor: Kirigami.Theme.highlightedTextColor
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Metrics.px(16)
            Accessible.name: placeholderText
            Accessible.searchEdit: true

            Keys.onPressed: event => menu.handleKey(event)
            onTextChanged: {
                pane.openFirst = false;
                launcher.results.queryString = menu.searching && !menu.command ? text : "";
                pane.scheduleRebuild();
            }

            background: Rectangle {
                radius: Metrics.controlRadius
                color: Qt.alpha(menu.fieldColor, menu.surfaceOpacity)
                border.width: 1.5
                border.color: searchField.activeFocus ? Kirigami.Theme.highlightColor : menu.separatorColor
            }

            Text {
                anchors.fill: parent
                anchors.leftMargin: searchField.leftPadding
                anchors.rightMargin: searchField.rightPadding
                visible: searchField.length === 0 && searchField.preeditText.length === 0
                text: searchField.placeholderText
                textFormat: Text.PlainText
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                color: searchField.placeholderTextColor
                font: searchField.font
                Accessible.ignored: true
            }
        }

        IconButton {
            id: viewButton

            readonly property bool clears: menu.query.length > 0

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Metrics.searchHeight
            height: Metrics.searchHeight
            text: clears ? i18n("Clear Search")
                : Plasmoid.configuration.viewMode === 1 ? i18n("Show as List") : i18n("Show as Grid")
            source: clears ? "window-close-symbolic"
                : Plasmoid.configuration.viewMode === 1 ? "view-list-details-symbolic" : "view-grid-symbolic"
            onClicked: {
                if (clears) {
                    searchField.clear();
                } else {
                    Plasmoid.configuration.viewMode = Plasmoid.configuration.viewMode === 1 ? 0 : 1;
                }
                searchField.forceActiveFocus();
            }
        }
    }

    Item {
        id: body

        // 1 while column 2 is there, 0 during a search
        property real reveal: menu.searching || menu.columnMode === 2 ? 0 : 1
        readonly property int sideWidth: menu.columnMode === 1 ? Metrics.column2CollapsedWidth : Metrics.column2Width
        readonly property int sideSpace: Math.round((sideWidth + Metrics.columnSpacing) * reveal)
        readonly property int railSpace: Metrics.column1Width + Metrics.columnSpacing
        readonly property int slots: Plasmoid.configuration.alignQuickActions && !menu.bottomRail && menu.columnMode !== 2
            ? Math.max(launcher.sessionModel.length, launcher.quickActions.length) : -1

        anchors.top: header.bottom
        anchors.topMargin: Metrics.bottomPadding
        anchors.left: header.left
        anchors.right: panel.right
        anchors.rightMargin: 1 + Metrics.rightPadding
        anchors.bottom: panel.bottom
        anchors.bottomMargin: 1 + Metrics.bottomPadding

        Behavior on reveal {
            NumberAnimation {
                duration: Metrics.shortAnimation
                easing.type: Easing.OutCubic
            }
        }

        Rail {
            id: rail

            anchors.left: parent.left
            anchors.bottom: parent.bottom
            horizontal: menu.bottomRail
            // The columns end 8 px from the border but start 14 px from it: the bar has 14 on both sides
            width: horizontal ? parent.width - (Metrics.padding - Metrics.rightPadding) : Metrics.column1Width
            height: horizontal ? Metrics.column1Width : parent.height
            slots: body.slots >= 0 ? body.slots : launcher.sessionModel.length
        }

        Item {
            id: columns

            anchors.fill: parent
            anchors.leftMargin: menu.bottomRail ? 0 : body.railSpace
            anchors.bottomMargin: menu.bottomRail ? body.railSpace : 0

            Item {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                // Room for the collapse button, which starts a bit above the column
                anchors.topMargin: -Metrics.px(4)
                width: Math.max(0, body.sideSpace - Metrics.columnSpacing)
                clip: body.reveal < 1
                visible: body.reveal > 0
                opacity: body.reveal

                SideColumn {
                    id: side

                    anchors.top: parent.top
                    anchors.topMargin: Metrics.px(4)
                    anchors.bottom: parent.bottom
                    width: body.sideWidth
                    compact: menu.columnMode === 1
                    enabled: !menu.searching
                    slots: body.slots >= 0 ? body.slots : launcher.quickActions.length
                }
            }

            AppsPane {
                id: pane

                anchors.fill: parent
                anchors.leftMargin: body.sideSpace
                anchors.bottomMargin: footer.visible ? footer.height - footer.overlap : 0
            }

            Item {
                id: footer

                // On the left layout it goes down to the border, below the end of the columns
                readonly property int overlap: menu.bottomRail ? 0 : Metrics.bottomPadding

                visible: menu.searching
                anchors.left: pane.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -overlap
                height: Metrics.footerHeight

                Rectangle {
                    width: parent.width
                    height: 1
                    color: menu.separatorColor
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: Metrics.px(12)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.px(16)

                    Repeater {
                        model: menu.command ? [
                            i18nc("Keyboard hint", "↵ run"),
                            i18nc("Keyboard hint", "Esc clear")
                        ] : [
                            i18nc("Keyboard hint", "↵ open"),
                            i18nc("Keyboard hint", "↑↓ move"),
                            i18nc("Keyboard hint", "Tab next group"),
                            i18nc("Keyboard hint", "Esc clear")
                        ]

                        Text {
                            required property string modelData

                            text: modelData
                            textFormat: Text.PlainText
                            color: menu.mutedText
                            font.family: Kirigami.Theme.defaultFont.family
                            font.pixelSize: Metrics.descriptionFont
                        }
                    }
                }
            }
        }
    }

    Kirigami.Icon {
        id: ghost

        visible: menu.dragging
        width: Metrics.favoriteIcon
        height: Metrics.favoriteIcon
        roundToIconSize: false
        source: menu.dragInfo.icon
        opacity: 0.85
        z: 10
    }

    Connections {
        target: launcher.results

        function onQueryStringChangeRequested(queryString, pos) {
            searchField.text = queryString;
            searchField.cursorPosition = pos;
        }
    }
}
