import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import "../code/logic.js" as Logic
import "lib"

// Column 3: the most used and all the apps, or the search results.
Item {
    id: pane

    readonly property bool searching: menu.searching
    readonly property bool gridView: !searching && Plasmoid.configuration.viewMode === 1
    readonly property int columns: gridView ? Math.max(1, Math.floor((list.width - scrollBar.width) / Metrics.gridCellWidth)) : 1

    property var items: []
    property var rows: []
    property int current: 0
    // The query the selection belongs to: it goes back to the top with a new one
    property string shownQuery
    property bool moved: false
    // Enter was pressed before there was anything to open
    property bool openFirst: false

    readonly property var results: launcher.results
    readonly property bool scrolling: list.moving

    function roleOf(model, name) {
        return model.KItemModels.KRoleNames.role(name);
    }

    function scheduleRebuild() {
        rebuildTimer.start();
    }

    function browseGroups() {
        const apps = launcher.appsById;
        const usedIds = Logic.mostUsed(launcher.frecency, launcher.favoriteIds,
            Array.from(Plasmoid.configuration.hiddenFromMostUsed), id => !!apps[id],
            Plasmoid.configuration.mostUsedCount);
        const style = gridView ? "grid" : "app";
        return [{
            title: i18n("Most used"),
            note: i18nc("How the most used apps are sorted, and how many they are", "frecency · %1", usedIds.length),
            style: style, columns: columns,
            items: usedIds.map(id => Object.assign({}, apps[id], { uid: "used:" + id }))
        }, {
            title: i18n("All apps · A–Z"),
            style: style, columns: columns,
            items: launcher.apps
        }];
    }

    function commandGroups(command) {
        const terminal = command.mode === "terminal";
        return [{
            title: terminal ? i18n("Command in a terminal") : i18n("Command"),
            style: "result", columns: 1,
            items: [{
                uid: "command", source: "command", mode: command.mode, command: command.command,
                title: command.command || i18n("Type a command"),
                subtitle: terminal ? i18n("Runs in a terminal, which stays open until you press Enter")
                    : i18n("Runs without a terminal"),
                icon: terminal ? "utilities-terminal" : "system-run",
                appId: "", favoriteId: "", badge: ""
            }]
        }];
    }

    function searchGroups() {
        const model = results;
        const role = name => roleOf(model, name);
        const idRole = role("matchId"), nameRole = role("display"), iconRole = role("decoration");
        const categoryRole = role("category"), textRole = role("subtext"), urlsRole = role("urls");
        const found = { apps: [], files: [], settings: [] };
        const others = {};
        const often = launcher.frecency.slice(0, 10);

        for (let row = 0; row < model.rowCount(); ++row) {
            const index = model.index(row, 0);
            const matchId = String(model.data(index, idRole) || "");
            const urls = model.data(index, urlsRole);
            const url = urls && urls.length ? String(urls[0]) : "";
            const category = String(model.data(index, categoryRole) || "");
            const kind = Logic.classify(matchId, url);
            const subtext = String(model.data(index, textRole) || "");
            const item = {
                uid: "match:" + matchId + ":" + model.data(index, nameRole),
                source: "results", row: row, matchId: matchId, url: url,
                title: String(model.data(index, nameRole) || ""),
                subtitle: subtext,
                icon: model.data(index, iconRole),
                appId: "", favoriteId: "", badge: ""
            };
            if (kind === "apps") {
                // An app's own actions, like "New Window", aren't the app itself
                if (matchId.indexOf("?action=") < 0) {
                    item.appId = Logic.appId(url || matchId);
                    const app = launcher.appsById[item.appId];
                    item.favoriteId = app ? app.favoriteId : "";
                    item.subtitle = subtext || (app ? app.subtitle : "");
                    item.badge = often.indexOf(item.appId) >= 0 ? i18n("often used") : "";
                }
                found.apps.push(item);
            } else if (kind === "files") {
                const path = Logic.tidyPath(url, launcher.homePath);
                item.subtitle = launcher.recentFiles.indexOf(url) >= 0
                    ? i18nc("%1 is the path of a file", "%1 · recently opened", path) : path;
                found.files.push(item);
            } else if (kind === "settings") {
                item.subtitle = matchId.indexOf("sessions") >= 0 ? i18n("Session action") : category;
                found.settings.push(item);
            } else {
                item.subtitle = subtext || category;
                (others[category] = others[category] || []).push(item);
            }
        }

        const group = (title, style, list) => ({
            title: i18nc("Title of a group of search results and how many they are", "%1 · %2", title, list.length),
            style: style, columns: 1, items: list
        });
        return [
            group(i18n("Applications"), "result", Logic.sortApps(found.apps, menu.query, launcher.frecency)),
            group(i18n("Files and folders"), "small", Logic.sortFiles(found.files, launcher.recentFiles)),
            group(i18n("Settings and actions"), "small", found.settings)
        ].concat(Object.keys(others).map(name => group(name, "small", others[name])));
    }

    function rebuild() {
        rebuildTimer.stop();
        const query = searching ? menu.query : "";
        const keep = moved && query === shownQuery && current >= 0 && current < items.length ? items[current].uid : "";
        const top = list.contentY - list.originY;
        const sameView = query === shownQuery;

        const next = Logic.layout(menu.command ? commandGroups(menu.command)
            : searching ? searchGroups() : browseGroups());
        const kept = keep ? next.items.findIndex(item => item.uid === keep) : -1;
        // Never let `current` and `items` disagree
        current = -1;
        items = next.items;
        rows = next.rows;
        current = kept >= 0 ? kept : items.length ? 0 : -1;
        if (kept < 0) {
            moved = false;
        }
        shownQuery = query;

        list.forceLayout();
        if (sameView && kept >= 0) {
            list.contentY = list.originY + Math.max(0, Math.min(top, list.contentHeight - list.height));
        } else if (!sameView || top <= 0) {
            list.positionViewAtBeginning();
        }

        if (openFirst && searching && current >= 0) {
            openFirst = false;
            activate(current);
        }
    }

    function reset() {
        moved = false;
        openFirst = false;
        rebuild();
        current = items.length ? 0 : -1;
        list.positionViewAtBeginning();
    }

    function select(index) {
        if (index < 0 || index >= items.length) {
            return;
        }
        current = index;
        moved = true;
        if (items[index].visualRow <= 1) {
            list.positionViewAtBeginning();
        } else {
            list.positionViewAtIndex(items[index].visualRow, ListView.Contain);
        }
    }

    function moveVertically(step) {
        select(Logic.moveVertically(rows, items, current, step));
    }

    function moveHorizontally(step) {
        select(current + step);
    }

    function moveToGroup(step) {
        select(Logic.moveToGroup(items, current, step));
    }

    function openCurrent() {
        if (rebuildTimer.running) {
            rebuild();
        }
        if (current >= 0) {
            activate(current);
        } else if (searching) {
            openFirst = true;
        }
    }

    function activate(index) {
        const item = items[index];
        if (item && launcher.openItem(item)) {
            menu.closeRequested();
        }
    }

    function openMenuForCurrent() {
        if (current < 0) {
            return;
        }
        const rowItem = list.itemAtIndex(items[current].visualRow);
        if (rowItem) {
            menu.openItemMenu(rowItem, Qt.point(Metrics.px(40), rowItem.height / 2), items[current]);
        }
    }

    onColumnsChanged: scheduleRebuild()
    onSearchingChanged: scheduleRebuild()
    Component.onCompleted: scheduleRebuild()

    Timer {
        id: rebuildTimer

        // Models change many rows at once, and results come in bursts
        interval: 20
        onTriggered: pane.rebuild()
    }

    Connections {
        target: launcher

        function onAppsChanged() { pane.scheduleRebuild(); }
        function onFrecencyChanged() { pane.scheduleRebuild(); }
        function onFavoriteIdsChanged() { pane.scheduleRebuild(); }
    }

    Connections {
        target: Plasmoid.configuration

        function onMostUsedCountChanged() { pane.scheduleRebuild(); }
        function onHiddenFromMostUsedChanged() { pane.scheduleRebuild(); }
        function onViewModeChanged() { pane.scheduleRebuild(); }
    }

    Connections {
        target: pane.results
        enabled: pane.searching

        function onRowsInserted() { pane.scheduleRebuild(); }
        function onRowsRemoved() { pane.scheduleRebuild(); }
        function onRowsMoved() { pane.scheduleRebuild(); }
        function onDataChanged() { pane.scheduleRebuild(); }
        function onModelReset() { pane.scheduleRebuild(); }
        function onLayoutChanged() { pane.scheduleRebuild(); }
        function onQueryingChanged() {
            if (!pane.results.querying) {
                pane.scheduleRebuild();
            }
        }
    }

    ListView {
        id: list

        anchors.fill: parent
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        acceptedButtons: Qt.NoButton
        activeFocusOnTab: false
        keyNavigationEnabled: false
        currentIndex: -1
        model: pane.rows
        Accessible.role: Accessible.List
        Accessible.name: pane.searching ? i18n("Search results") : i18n("Applications")

        // Thin enough to stay in the margin, instead of covering the text
        T.ScrollBar.vertical: T.ScrollBar {
            id: scrollBar

            width: Metrics.px(8)
            padding: Metrics.px(2)
            minimumSize: 0.08
            visible: size < 1

            contentItem: Rectangle {
                radius: width / 2
                color: menu.mutedText
                opacity: scrollBar.pressed || scrollBar.hovered ? 0.9 : scrollBar.active ? 0.5 : 0.25
            }
        }

        delegate: Item {
            id: row

            required property var modelData

            width: ListView.view.width
            height: modelData.kind === "divider" ? Metrics.dividerHeight
                : modelData.kind === "title" ? Metrics.sectionHeight
                : modelData.style === "grid" ? Metrics.gridCellHeight
                : modelData.style === "result" ? Metrics.resultRow
                : modelData.style === "small" ? Metrics.smallRow : Metrics.appRow

            Rectangle {
                visible: row.modelData.kind === "divider"
                x: Metrics.px(10)
                y: Metrics.px(8)
                width: parent.width - 2 * x
                height: 1
                color: menu.separatorColor
            }

            Text {
                visible: row.modelData.kind === "title"
                anchors.left: parent.left
                anchors.leftMargin: Metrics.px(10)
                anchors.right: note.left
                anchors.rightMargin: Metrics.px(8)
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.title || ""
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

            Text {
                id: note

                visible: row.modelData.kind === "title"
                anchors.right: parent.right
                anchors.rightMargin: Metrics.px(10)
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.note || ""
                textFormat: Text.PlainText
                color: menu.mutedText
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: Metrics.titleFont
            }

            Row {
                Repeater {
                    model: row.modelData.kind === "cells" ? row.modelData.cells : []

                    AppItem {
                        id: appItem

                        required property int modelData

                        // The grid leaves room for the scroll bar, rows have it in their margin
                        width: row.modelData.style === "grid" ? Math.floor((row.width - scrollBar.width) / row.modelData.columns) : row.width
                        height: row.height
                        style: row.modelData.style
                        info: pane.items[modelData] || ({ title: "", subtitle: "", icon: "" })
                        selected: pane.current === modelData
                        onClicked: pane.activate(modelData)

                        TapHandler {
                            acceptedButtons: Qt.RightButton
                            onTapped: eventPoint => {
                                pane.select(appItem.modelData);
                                menu.openItemMenu(appItem, eventPoint.position, appItem.info);
                            }
                        }

                        DragSource {
                            info: appItem.info
                        }
                    }
                }
            }
        }
    }

    PlasmaExtras.PlaceholderMessage {
        anchors.centerIn: parent
        width: parent.width - 4 * Metrics.padding
        visible: pane.searching && !menu.command && pane.items.length === 0 && !pane.results.querying && !rebuildTimer.running
        iconName: "edit-none"
        text: i18nc("@info:status", "No matches")
    }
}
