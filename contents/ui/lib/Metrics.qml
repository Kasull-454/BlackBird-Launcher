pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami

// Every size of the menu. The numbers are the design's px at the default font
// (gridUnit 18) and grow with it. Even sizes stay even, so that centering
// something in something else never ends up on half a pixel.
QtObject {
    readonly property real factor: Kirigami.Units.gridUnit / 18

    function px(size) {
        return size % 2 === 0 ? 2 * Math.round(size * factor / 2) : Math.max(1, Math.round(size * factor));
    }

    readonly property int outerMargin: px(12)
    // Between the icon in the panel and the visible border of the popup, like
    // FairyWren: it includes outerMargin, which is part of the window
    readonly property int panelGap: px(16)
    readonly property int popupRadius: px(18)
    readonly property int padding: px(14)
    readonly property int rightPadding: px(8)
    readonly property int bottomPadding: px(10)
    readonly property int columnSpacing: px(10)

    readonly property int searchHeight: px(44)
    readonly property int headerSpacing: px(12)
    readonly property int controlRadius: px(12)
    readonly property int logoIconSize: px(30)

    // Column 1: the logo is centered in a container of this same width
    readonly property int column1Width: px(52)
    readonly property int railRadius: px(14)

    // Shared by the session controls and the quick actions: do not give
    // either block its own numbers, they have to line up.
    readonly property int rowHeight: px(40)
    readonly property int rowSpacing: px(8)
    readonly property int stackPadding: px(8)
    readonly property int symbolicIcon: px(18)
    readonly property int favoriteIcon: px(32)

    readonly property int column2Width: px(156)
    readonly property int column2CollapsedWidth: px(44)
    readonly property int folderRowHeight: px(38)
    readonly property int folderRowInset: px(2)

    readonly property int sectionHeight: px(26)
    readonly property int dividerHeight: px(16) + 1
    readonly property int appRow: px(50)
    readonly property int resultRow: px(54)
    readonly property int smallRow: px(46)
    readonly property int gridCellWidth: px(92)
    readonly property int gridCellHeight: px(92)
    readonly property int footerHeight: px(38)

    readonly property int titleFont: px(11)
    readonly property int nameFont: px(14)
    readonly property int descriptionFont: px(12)

    readonly property int shortAnimation: Math.min(150, Kirigami.Units.longDuration)
}
