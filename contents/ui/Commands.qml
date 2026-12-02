import QtQuick
import org.kde.plasma.plasma5support as P5Support
import "../code/logic.js" as Logic

// Runs shell commands.
P5Support.DataSource {
    id: commands

    property var callbacks: ({})
    property int serial: 0

    engine: "executable"
    connectedSources: []

    onNewData: (source, data) => {
        disconnectSource(source);
        const callback = callbacks[source];
        delete callbacks[source];
        if (callback) {
            callback(String(data["stdout"] || "").trim());
        }
    }

    // Starts something and forgets about it. `delay`, in seconds, gives the menu time to disappear.
    function run(command, delay) {
        query(Logic.detached(command, delay || 0), null);
    }

    function query(command, callback) {
        // The engine ignores a command that's already running: the comment makes them all different
        const source = command + " #" + (++serial);
        callbacks[source] = callback;
        connectSource(source);
    }
}
