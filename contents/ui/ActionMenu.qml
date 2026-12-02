// From FairyWren App Menu by FreshDoctor (GPL-3.0-or-later)
import QtQuick
import org.kde.plasma.extras as PExtras

Item {
    id: root

    property QtObject menu
    property Item visualParent
    property variant actionList
    property bool opened: menu ? (menu.status !== PExtras.Menu.Closed) : false

    signal actionClicked(string actionId, variant actionArgument)
    signal closed()

    function open(x, y) {
        if (!actionList)
            return ;

        if (x && y)
            menu.open(x, y);
        else
            menu.open();
    }

    function refreshMenu() {
        if (menu)
            menu.destroy();

        if (!actionList)
            return ;

        menu = contextMenuComponent.createObject(root);
        fillMenu(menu, actionList);
    }

    function fillMenu(menu, items) {
        items.forEach(function(actionItem) {
            if (actionItem.subActions) {
                var submenuItem = contextSubmenuItemComponent.createObject(menu, {
                    "actionItem": actionItem
                });
                fillMenu(submenuItem.submenu, actionItem.subActions);
            } else {
                var item = contextMenuItemComponent.createObject(menu, {
                    "actionItem": actionItem
                });
            }
        });
    }

    onActionListChanged: refreshMenu()
    onOpenedChanged: {
        if (!opened)
            closed();

    }

    Component {
        id: contextMenuComponent

        PExtras.Menu {
            visualParent: root.visualParent
        }

    }

    Component {
        id: contextSubmenuItemComponent

        PExtras.MenuItem {
            id: submenuItem

            property variant actionItem
            property PExtras.Menu submenu

            text: actionItem.text ? actionItem.text : ""
            icon: actionItem.icon ? actionItem.icon : null

            submenu: PExtras.Menu {
                visualParent: submenuItem.action
            }

        }

    }

    Component {
        id: contextMenuItemComponent

        PExtras.MenuItem {
            property variant actionItem

            text: actionItem.text ? actionItem.text : ""
            enabled: actionItem.type !== "title" && ("enabled" in actionItem ? actionItem.enabled : true)
            separator: actionItem.type === "separator"
            section: actionItem.type === "title"
            icon: actionItem.icon ? actionItem.icon : null
            checkable: actionItem.checkable ? actionItem.checkable : false
            checked: actionItem.checked ? actionItem.checked : false
            onClicked: {
                root.actionClicked(actionItem.actionId, actionItem.actionArgument);
            }
        }

    }

}
