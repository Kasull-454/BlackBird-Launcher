import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import "../code/defaults.js" as Defaults

ConfigPage {
    id: page

    function setSession(id, shown) {
        const current = Array.from(page.cfg_sessionControls || []);
        page.cfg_sessionControls = Defaults.sessionControls(i18n).map(control => control.id)
            .filter(other => other === id ? shown : current.indexOf(other) >= 0);
    }

    Kirigami.FormLayout {
        IconPicker {
            Kirigami.FormData.label: i18n("Panel icon:")
            iconName: page.cfg_icon || ""
            fallbackIcon: "start-here-kde-symbolic"
            onPicked: name => page.cfg_icon = name
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Position and size")
        }

        QQC2.ButtonGroup { id: positionGroup }

        QQC2.RadioButton {
            Kirigami.FormData.label: i18n("Open the menu:")
            text: i18n("Aligned with the launcher icon")
            QQC2.ButtonGroup.group: positionGroup
            checked: page.cfg_launcherPosition === 0
            onClicked: page.cfg_launcherPosition = 0
        }
        QQC2.RadioButton {
            text: i18n("At the bottom center of the screen")
            QQC2.ButtonGroup.group: positionGroup
            checked: page.cfg_launcherPosition === 1
            onClicked: page.cfg_launcherPosition = 1
        }

        QQC2.ButtonGroup { id: railGroup }

        QQC2.RadioButton {
            Kirigami.FormData.label: i18n("Favorites and session bar:")
            text: i18n("On the left")
            QQC2.ButtonGroup.group: railGroup
            checked: page.cfg_railPosition === 0
            onClicked: page.cfg_railPosition = 0
        }
        QQC2.RadioButton {
            text: i18n("At the bottom")
            QQC2.ButtonGroup.group: railGroup
            checked: page.cfg_railPosition === 1
            onClicked: page.cfg_railPosition = 1
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Size:")

            QQC2.SpinBox {
                from: 520
                to: 1600
                stepSize: 20
                value: page.cfg_popupWidth || 680
                onValueModified: page.cfg_popupWidth = value
                Accessible.name: i18n("Width")
            }
            QQC2.Label { text: "×" }
            QQC2.SpinBox {
                from: 560
                to: 1600
                stepSize: 20
                value: page.cfg_popupHeight || 860
                onValueModified: page.cfg_popupHeight = value
                Accessible.name: i18n("Height")
            }
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Logo")
        }

        IconPicker {
            Kirigami.FormData.label: i18n("Logo:")
            iconName: page.cfg_logoIcon || ""
            fallbackIcon: "start-here-kde"
            onPicked: name => page.cfg_logoIcon = name
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Logo size:")
            model: [i18n("52 × 44, as wide as the bar"), i18n("48 × 48, square")]
            currentIndex: page.cfg_logoVariant || 0
            onActivated: index => page.cfg_logoVariant = index
        }
        QQC2.TextField {
            Kirigami.FormData.label: i18n("Command on click:")
            Layout.fillWidth: true
            text: page.cfg_logoCommand || ""
            placeholderText: i18n("Nothing")
            onTextEdited: page.cfg_logoCommand = text
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Contents")
        }

        QQC2.SpinBox {
            Kirigami.FormData.label: i18n("Most used apps:")
            from: 0
            to: 10
            value: page.cfg_mostUsedCount ?? 5
            textFromValue: value => value === 0 ? i18nc("No most used apps", "None") : String(value)
            valueFromText: text => parseInt(text) || 0
            onValueModified: page.cfg_mostUsedCount = value
        }
        QQC2.Button {
            readonly property int hidden: Array.from(page.cfg_hiddenFromMostUsed || []).filter(id => id).length

            visible: hidden > 0
            icon.name: "view-visible"
            text: i18np("Show again the hidden app", "Show again the %1 hidden apps", hidden)
            onClicked: page.cfg_hiddenFromMostUsed = []
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Show apps as:")
            model: [i18n("List"), i18n("Grid")]
            currentIndex: page.cfg_viewMode || 0
            onActivated: index => page.cfg_viewMode = index
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Folders and actions column:")
            model: [i18n("Shown"), i18n("Collapsed"), i18n("Hidden")]
            currentIndex: page.cfg_columnMode || 0
            onActivated: index => page.cfg_columnMode = index
        }

        ColumnLayout {
            Kirigami.FormData.label: i18n("Session controls:")
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            spacing: 0

            Repeater {
                model: Defaults.sessionControls(i18n)

                QQC2.CheckBox {
                    required property var modelData

                    text: modelData.name
                    checked: Array.from(page.cfg_sessionControls || []).indexOf(modelData.id) >= 0
                    onClicked: page.setSession(modelData.id, checked)
                }
            }
        }

        QQC2.Button {
            Kirigami.FormData.label: i18n("Search:")
            icon.name: "plasma-search"
            text: i18n("Choose What to Search…")
            onClicked: KCM.KCMLauncher.openSystemSettings("kcm_plasmasearch")
        }
    }
}
