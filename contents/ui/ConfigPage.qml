import QtQuick
import org.kde.kcmutils as KCM

// Plasma gives every page all of the settings, and saves only the page on
// screen: they all have to be here, not only the ones each page edits.
// A key added to main.xml has to be added here too.
KCM.SimpleKCM {
    // Injected by Plasma 6.7 and later
    property var cfg_expanding
    property var cfg_length
    property var cfg_expandingDefault
    property var cfg_lengthDefault

    property var cfg_icon
    property var cfg_iconDefault
    property var cfg_launcherPosition
    property var cfg_launcherPositionDefault
    property var cfg_popupWidth
    property var cfg_popupWidthDefault
    property var cfg_popupHeight
    property var cfg_popupHeightDefault
    property var cfg_railPosition
    property var cfg_railPositionDefault
    property var cfg_sessionControls
    property var cfg_sessionControlsDefault
    property var cfg_logoIcon
    property var cfg_logoIconDefault
    property var cfg_logoVariant
    property var cfg_logoVariantDefault
    property var cfg_logoCommand
    property var cfg_logoCommandDefault
    property var cfg_mostUsedCount
    property var cfg_mostUsedCountDefault
    property var cfg_hiddenFromMostUsed
    property var cfg_hiddenFromMostUsedDefault
    property var cfg_viewMode
    property var cfg_viewModeDefault
    property var cfg_columnMode
    property var cfg_columnModeDefault
    property var cfg_folders
    property var cfg_foldersDefault
    property var cfg_showPlaces
    property var cfg_showPlacesDefault
    property var cfg_quickActions
    property var cfg_quickActionsDefault
    property var cfg_alignQuickActions
    property var cfg_alignQuickActionsDefault
    property var cfg_lightColorScheme
    property var cfg_lightColorSchemeDefault
    property var cfg_darkColorScheme
    property var cfg_darkColorSchemeDefault
    property var cfg_backgroundOpacity
    property var cfg_backgroundOpacityDefault
    property var cfg_backgroundBlur
    property var cfg_backgroundBlurDefault
    property var cfg_iconAnimation
    property var cfg_iconAnimationDefault
    property var cfg_animateOnOpen
    property var cfg_animateOnOpenDefault
    property var cfg_searchCommands
    property var cfg_searchCommandsDefault
    property var cfg_commandTerminal
    property var cfg_commandTerminalDefault
    property var cfg_commandShell
    property var cfg_commandShellDefault
}
