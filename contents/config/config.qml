import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-desktop-plasma"
        source: "ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Quick Actions")
        icon: "system-run"
        source: "ConfigActions.qml"
    }
    ConfigCategory {
        name: i18n("Folders")
        icon: "folder"
        source: "ConfigFolders.qml"
    }
}
