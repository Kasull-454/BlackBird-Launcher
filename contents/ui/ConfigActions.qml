import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../code/defaults.js" as Defaults

ConfigPage {
    id: page

    readonly property var types: Defaults.actionTypes(i18n)
    readonly property int sessionCount: Array.from(cfg_sessionControls || []).filter(id => id).length
    // Whether "Switch Theme" is one of the actions
    property bool hasTheme: false
    property bool loaded: false

    // The list being edited is a ListModel, and not the JSON, so that rows
    // (and the text field one is typing in) aren't made again at every change
    function load() {
        actions.clear();
        for (const action of Defaults.parseList(cfg_quickActions, Defaults.defaultActions())) {
            actions.append({
                type: String(action.type || "command"), name: String(action.name || ""),
                icon: String(action.icon || ""), command: String(action.command || "")
            });
        }
        loaded = true;
        updateHasTheme();
    }

    function store() {
        const list = [];
        for (let i = 0; i < actions.count; ++i) {
            const row = actions.get(i);
            list.push({ type: row.type, name: row.name, icon: row.icon, command: row.command });
        }
        cfg_quickActions = JSON.stringify(list);
        updateHasTheme();
    }

    function updateHasTheme() {
        hasTheme = false;
        for (let i = 0; i < actions.count; ++i) {
            hasTheme = hasTheme || actions.get(i).type === "theme";
        }
    }

    function edit(index, key, value) {
        actions.setProperty(index, key, value);
        store();
    }

    Component.onCompleted: load()

    ListModel {
        id: actions
    }

    Commands {
        id: commands
    }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        QQC2.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: i18n("These are the entries at the bottom of the second column. Leave the text empty to use the standard one. Commands run with sh, so pipes and && work.")
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: page.loaded && actions.count !== page.sessionCount
            type: Kirigami.MessageType.Information
            text: i18n("There are %1 quick actions and %2 session controls: with the same number of both, every action lines up with a control.", actions.count, page.sessionCount)
        }

        Repeater {
            model: actions

            QQC2.Frame {
                id: card

                required property int index
                required property string type
                required property string name
                required property string icon
                required property string command

                readonly property var base: page.types.find(t => t.type === type) || page.types[0]

                Layout.fillWidth: true

                contentItem: GridLayout {
                    columns: 3
                    columnSpacing: Kirigami.Units.smallSpacing
                    rowSpacing: Kirigami.Units.smallSpacing

                    IconPicker {
                        Layout.rowSpan: card.type === "command" ? 2 : 1
                        Layout.alignment: Qt.AlignTop
                        iconName: card.icon
                        fallbackIcon: card.base.icon
                        onPicked: name => page.edit(card.index, "icon", name)
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        QQC2.TextField {
                            id: nameField

                            Layout.fillWidth: true
                            placeholderText: card.base.name
                            Accessible.name: i18n("Text")
                            Component.onCompleted: text = card.name
                            onTextEdited: page.edit(card.index, "name", text)
                        }
                        QQC2.ComboBox {
                            Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                            model: page.types.map(t => t.name)
                            currentIndex: page.types.indexOf(card.base)
                            Accessible.name: i18n("Action")
                            onActivated: index => page.edit(card.index, "type", page.types[index].type)
                        }
                    }

                    ListTools {
                        index: card.index
                        count: actions.count
                        onMove: to => {
                            actions.move(card.index, to, 1);
                            page.store();
                        }
                        onRemoved: {
                            actions.remove(card.index);
                            page.store();
                        }
                    }

                    QQC2.TextField {
                        id: commandField

                        Layout.fillWidth: true
                        visible: card.type === "command"
                        font.family: "monospace"
                        placeholderText: i18n("Command, for example: konsole -e btop")
                        Accessible.name: i18n("Command")
                        Component.onCompleted: text = card.command
                        onTextEdited: page.edit(card.index, "command", text)
                    }

                    QQC2.Button {
                        Layout.fillWidth: true
                        visible: card.type === "command"
                        enabled: card.command.length > 0
                        icon.name: "media-playback-start"
                        text: i18n("Try")
                        Accessible.description: i18n("Runs the command now")
                        onClicked: commands.run(card.command)
                    }
                }
            }
        }

        RowLayout {
            QQC2.Button {
                icon.name: "list-add"
                text: i18n("Add Action")
                onClicked: {
                    actions.append({ type: "command", name: "", icon: "", command: "" });
                    page.store();
                }
            }
            QQC2.Button {
                icon.name: "edit-undo"
                text: i18n("Restore Defaults")
                onClicked: {
                    page.cfg_quickActions = "";
                    page.load();
                }
            }
        }

        QQC2.CheckBox {
            text: i18n("Line up with the session controls, when the bar is on the left")
            checked: page.cfg_alignQuickActions ?? true
            onClicked: page.cfg_alignQuickActions = checked
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            visible: page.hasTheme
        }

        Kirigami.FormLayout {
            Layout.fillWidth: true
            visible: page.hasTheme

            Repeater {
                model: [
                    { key: "cfg_lightColorScheme", label: i18n("Light color scheme:") },
                    { key: "cfg_darkColorScheme", label: i18n("Dark color scheme:") }
                ]

                QQC2.ComboBox {
                    required property var modelData

                    Kirigami.FormData.label: modelData.label
                    Layout.fillWidth: true
                    editable: true
                    model: schemes.names
                    Component.onCompleted: editText = page[modelData.key] || ""
                    onModelChanged: Qt.callLater(() => editText = page[modelData.key] || "")
                    onActivated: index => page[modelData.key] = textAt(index)
                    onAccepted: page[modelData.key] = editText
                }
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            visible: page.hasTheme
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            text: i18n("\"Switch Theme\" goes from one to the other, and remembers the scheme in use when it leaves it. To do something else, like running Matugen, use a custom command.")
        }
    }

    QtObject {
        id: schemes

        property var names: []

        Component.onCompleted: commands.query("LC_ALL=C plasma-apply-colorscheme --list-schemes", output => {
            names = output.split("\n").filter(line => line.startsWith(" * "))
                .map(line => line.substring(3).replace(/ \(.*\)$/, "").trim());
        })
    }
}
