import QtQuick
import org.kde.kirigami as Kirigami

// A short movement of an icon: on hover, and when the menu opens. The idea
// and the shapes of the movements come from AppGrid (xarbit, GPL-2.0-or-later).
// Each one ends where it started, and none runs with Plasma's animations off.
Item {
    id: motion

    // What moves (its scale and rotation)
    required property Item target
    // 0 = none, 1 = shake, 2 = bounce, 3 = pop, 4 = spin (the iconAnimation setting)
    property int kind: 0

    // Plasma's animation speed: 1 at the default
    readonly property real speed: Kirigami.Units.longDuration / 200

    function play() {
        if (kind <= 0 || Kirigami.Units.longDuration <= 0 || running()) {
            return;
        }
        const animation = [null, shake, bounce, pop, spin][kind];
        if (animation) {
            animation.restart();
        }
    }

    function running() {
        return shake.running || bounce.running || pop.running || spin.running;
    }

    SequentialAnimation {
        id: shake

        NumberAnimation { target: motion.target; property: "rotation"; from: 0; to: 8; duration: 50 * motion.speed; easing.type: Easing.InOutQuad }
        NumberAnimation { target: motion.target; property: "rotation"; to: -7; duration: 90 * motion.speed; easing.type: Easing.InOutQuad }
        NumberAnimation { target: motion.target; property: "rotation"; to: 5; duration: 80 * motion.speed; easing.type: Easing.InOutQuad }
        NumberAnimation { target: motion.target; property: "rotation"; to: -3; duration: 70 * motion.speed; easing.type: Easing.InOutQuad }
        NumberAnimation { target: motion.target; property: "rotation"; to: 2; duration: 60 * motion.speed; easing.type: Easing.InOutQuad }
        NumberAnimation { target: motion.target; property: "rotation"; to: 0; duration: 50 * motion.speed; easing.type: Easing.OutQuad }
    }

    SequentialAnimation {
        id: bounce

        NumberAnimation { target: motion.target; property: "scale"; from: 1; to: 0.85; duration: 80 * motion.speed; easing.type: Easing.InQuad }
        NumberAnimation { target: motion.target; property: "scale"; to: 1.15; duration: 120 * motion.speed; easing.type: Easing.OutQuad }
        NumberAnimation { target: motion.target; property: "scale"; to: 0.95; duration: 100 * motion.speed; easing.type: Easing.InOutQuad }
        NumberAnimation { target: motion.target; property: "scale"; to: 1; duration: 100 * motion.speed; easing.type: Easing.OutQuad }
    }

    SequentialAnimation {
        id: pop

        NumberAnimation { target: motion.target; property: "scale"; from: 1; to: 1.2; duration: 150 * motion.speed; easing.type: Easing.OutBack }
        NumberAnimation { target: motion.target; property: "scale"; to: 1; duration: 200 * motion.speed; easing.type: Easing.InOutQuad }
    }

    SequentialAnimation {
        id: spin

        NumberAnimation { target: motion.target; property: "rotation"; from: 0; to: 360; duration: 400 * motion.speed; easing.type: Easing.InOutCubic }
        PropertyAction { target: motion.target; property: "rotation"; value: 0 }
    }
}
