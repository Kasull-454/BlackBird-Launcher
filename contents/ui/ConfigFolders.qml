import QtCore
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../code/defaults.js" as Defaults
import "../code/logic.js" as Logic

ConfigPage {
    id: page

    readonly property string homePath: Logic.tidyPath(StandardPaths.writableLocation(StandardPaths.HomeLocation), "")

    function standardFolders() {
        const folder = (location, name, icon) => ({
            name: name, icon: icon, url: StandardPaths.writableLocation(location).toString()
        });
        return [
            folder(StandardPaths.HomeLocation, i18nc("The home folder", "Home"), "user-home-symbolic"),
            folder(StandardPaths.DocumentsLocation, i18n("Documents"), "folder-documents-symbolic"),
            folder(StandardPaths.DownloadLocation, i18n("Downloads"), "folder-download-symbolic"),
            folder(StandardPaths.PicturesLocation, i18n("Pictures"), "folder-pictures-symbolic")
        ];
    }

    function load() {
        folders.clear();
        for (const folder of Defaults.parseList(cfg_folders, standardFolders())) {
            folders.append({
                name: String(folder.name || ""), icon: String(folder.icon || ""), url: String(folder.url || "")
            });
        }
    }

    function store() {
        const list = [];
        for (let i = 0; i < folders.count; ++i) {
            const row = folders.get(i);
            list.push({ name: row.name, icon: row.icon, url: row.url });
        }
        cfg_folders = JSON.stringify(list);
    }

    Component.onCompleted: load()

    ListModel {
        id: folders
    }

    FolderDialog {
        id: folderDialog

        currentFolder: StandardPaths.writableLocation(StandardPaths.HomeLocation)
        onAccepted: {
            const url = selectedFolder.toString();
            const path = Logic.tidyPath(url, "");
            folders.append({
                name: path.substring(path.lastIndexOf("/") + 1) || path, icon: "folder-symbolic", url: url
            });
            page.store();
        }
    }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        Repeater {
            model: folders

            RowLayout {
                id: row

                required property int index
                required property string name
                required property string icon
                required property string url

                Layout.fillWidth: true

                IconPicker {
                    iconName: row.icon
                    fallbackIcon: "folder-symbolic"
                    onPicked: name => {
                        folders.setProperty(row.index, "icon", name);
                        page.store();
                    }
                }
                QQC2.TextField {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 10
                    Accessible.name: i18n("Name")
                    Component.onCompleted: text = row.name
                    onTextEdited: {
                        folders.setProperty(row.index, "name", text);
                        page.store();
                    }
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    elide: Text.ElideMiddle
                    textFormat: Text.PlainText
                    text: Logic.tidyPath(row.url, page.homePath)
                }
                ListTools {
                    index: row.index
                    count: folders.count
                    onMove: to => {
                        folders.move(row.index, to, 1);
                        page.store();
                    }
                    onRemoved: {
                        folders.remove(row.index);
                        page.store();
                    }
                }
            }
        }

        RowLayout {
            QQC2.Button {
                icon.name: "list-add"
                text: i18n("Add Folder…")
                onClicked: folderDialog.open()
            }
            QQC2.Button {
                icon.name: "edit-undo"
                text: i18n("Restore Defaults")
                onClicked: {
                    page.cfg_folders = "";
                    page.load();
                }
            }
        }

        QQC2.CheckBox {
            text: i18n("Also show the places I added to Dolphin")
            checked: page.cfg_showPlaces ?? true
            onClicked: page.cfg_showPlaces = checked
        }
    }
}
