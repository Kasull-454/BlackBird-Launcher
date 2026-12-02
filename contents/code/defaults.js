.pragma library

// The kinds of quick action. "command" runs whatever the user typed.
function actionTypes(i18n) {
    return [
        { type: "command", name: i18n("Custom command"), icon: "system-run-symbolic" },
        { type: "settings", name: i18n("Settings"), icon: "preferences-system-symbolic" },
        { type: "screenshot", name: i18n("Screenshot"), icon: "camera-photo-symbolic" },
        { type: "dnd", name: i18n("Do Not Disturb"), icon: "notifications-disabled-symbolic" },
        { type: "theme", name: i18n("Switch Theme"), icon: "contrast-symbolic" },
        { type: "clipboard", name: i18n("Clipboard"), icon: "edit-paste-symbolic" }
    ];
}

function defaultActions() {
    return ["settings", "screenshot", "dnd", "theme", "clipboard"].map(type => ({ type: type, name: "", icon: "", command: "" }));
}

function parseList(json, fallback) {
    if (!json) {
        return fallback;
    }
    try {
        const list = JSON.parse(json);
        return Array.isArray(list) ? list.filter(entry => entry && typeof entry === "object") : fallback;
    } catch (e) {
        return fallback;
    }
}

// An empty name or icon means "the built-in one", so it stays translated.
function resolveAction(action, i18n) {
    const types = actionTypes(i18n);
    const base = types.find(t => t.type === action.type) || types[0];
    return {
        type: base.type,
        name: action.name || base.name,
        icon: action.icon || base.icon,
        command: action.command || ""
    };
}

function sessionControls(i18n) {
    return [
        { id: "lock", name: i18n("Lock"), icon: "system-lock-screen-symbolic", can: "canLock" },
        { id: "suspend", name: i18n("Sleep"), icon: "system-suspend-symbolic", can: "canSuspend" },
        { id: "logout", name: i18n("Log Out"), icon: "system-log-out-symbolic", can: "canLogout" },
        { id: "reboot", name: i18n("Restart"), icon: "system-reboot-symbolic", can: "canReboot" },
        { id: "shutdown", name: i18n("Shut Down"), icon: "system-shutdown-symbolic", can: "canShutdown" }
    ];
}
