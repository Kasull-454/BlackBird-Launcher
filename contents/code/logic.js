.pragma library

// Pure functions, without any QML: see tests/test_logic.js

// Favorites are "applications:foo.desktop", the most used ones "foo.desktop",
// and search results only have the path of the desktop file.
function appId(id) {
    let s = String(id || "");
    if (s.startsWith("applications:")) {
        s = s.substring("applications:".length);
    }
    s = s.split("?")[0];
    if (s.startsWith("file://") || s.startsWith("/")) {
        s = s.substring(s.lastIndexOf("/") + 1);
    }
    return s;
}

// Which group a search result belongs to. It looks at the ids, as the
// categories are translated. Settings modules have a .desktop URL too, so
// they have to be ruled out before looking at it.
function classify(matchId, url) {
    const id = String(matchId || "");
    const link = String(url || "");
    if (/^(krunner_)?(systemsettings|sessions|powerdevil|keys|kwin|plasma-desktop|activities)(_|$)/i.test(id)) {
        return "settings";
    }
    if (id.startsWith("applications:")) {
        return "apps";
    }
    if (link.startsWith("file://")) {
        return link.endsWith(".desktop") && id.startsWith("exec://") ? "apps" : "files";
    }
    return "other";
}

// 0 = the name starts with it, 1 = one of its words does, 2 = contained, 3 = only keywords or description
function nameRank(name, query) {
    const n = String(name).toLocaleLowerCase();
    const q = String(query).trim().toLocaleLowerCase();
    if (!q || n.startsWith(q)) {
        return 0;
    }
    const at = n.indexOf(q);
    if (at < 0) {
        return 3;
    }
    return n.split(/[\s\-_.]+/).some(word => word.startsWith(q)) ? 1 : 2;
}

function sortApps(results, query, frecency) {
    const usage = id => {
        const at = frecency.indexOf(id);
        return at < 0 ? frecency.length : at;
    };
    return results
        .map((r, i) => ({ r: r, i: i, rank: nameRank(r.title, query), used: usage(r.appId) }))
        .sort((a, b) => a.rank - b.rank || a.used - b.used || a.i - b.i)
        // Apps that only match by keyword fill the group up to 5, so they don't
        // push files and settings away. They are all there if no name matches.
        .filter((x, at, all) => x.rank < 3 || all[0].rank === 3 || at < 5)
        .map(x => x.r);
}

// Recently used files first, otherwise in the order they came; no duplicates
function sortFiles(results, recent) {
    const seen = {};
    return results
        .filter(r => {
            const key = String(r.url).replace(/\/$/, "");
            if (seen[key]) {
                return false;
            }
            seen[key] = true;
            return true;
        })
        .map((r, i) => ({ r: r, i: i, at: recent.indexOf(r.url) }))
        .sort((a, b) => (a.at < 0 ? 1e6 : a.at) - (b.at < 0 ? 1e6 : b.at) || a.i - b.i)
        .map(x => x.r);
}

function mostUsed(frecency, favorites, hidden, known, count) {
    return frecency
        .filter(id => favorites.indexOf(id) < 0 && hidden.indexOf(id) < 0 && known(id))
        .slice(0, Math.max(0, count));
}

// groups: [{title, note, height, columns, items}] -> {items, rows}
// Each row is a title, a divider, or `cells`, a list of indexes into items.
function layout(groups) {
    const items = [];
    const rows = [];
    groups.filter(g => g.items.length > 0).forEach((group, g) => {
        if (g > 0) {
            rows.push({ kind: "divider" });
        }
        rows.push({ kind: "title", title: group.title, note: group.note || "" });
        for (let i = 0; i < group.items.length; i += group.columns) {
            const cells = [];
            for (let c = i; c < Math.min(i + group.columns, group.items.length); ++c) {
                cells.push(items.length);
                items.push(Object.assign({ group: g, visualRow: rows.length }, group.items[c]));
            }
            rows.push({ kind: "cells", style: group.style, columns: group.columns, cells: cells });
        }
    });
    return { items: items, rows: rows };
}

function moveVertically(rows, items, current, step) {
    if (current < 0 || current >= items.length) {
        return items.length ? 0 : -1;
    }
    const from = items[current].visualRow;
    const column = rows[from].cells.indexOf(current);
    let target = current;
    let left = Math.abs(step);
    for (let r = from + Math.sign(step); r >= 0 && r < rows.length && left > 0; r += Math.sign(step)) {
        if (rows[r].kind === "cells") {
            target = rows[r].cells[Math.min(column, rows[r].cells.length - 1)];
            --left;
        }
    }
    return target;
}

function moveToGroup(items, current, step) {
    if (!items.length) {
        return -1;
    }
    const count = items[items.length - 1].group + 1;
    const from = current >= 0 && current < items.length ? items[current].group : 0;
    const wanted = (from + step + count) % count;
    return items.findIndex(i => i.group === wanted);
}

function tidyPath(url, home) {
    let path;
    try {
        path = decodeURIComponent(String(url).replace(/^file:\/\//, ""));
    } catch (e) {
        path = String(url).replace(/^file:\/\//, "");
    }
    if (path.length > 1) {
        path = path.replace(/\/$/, "");
    }
    return home && (path === home || path.startsWith(home + "/")) ? "~" + path.substring(home.length) : path;
}

// Where the popup goes. All rectangles are in global coordinates.
//   mode: 0 = aligned with the icon, 1 = bottom center of the screen
//   edge: the panel's edge: "top", "bottom", "left", "right" or "" (on the desktop)
//   gap: between the icon and the popup, on the panel's side
// On that side it starts from the icon, not from the space the panel reserves:
// that has a floating panel's empty margins too, and nothing for one that hides.
function place(mode, edge, width, height, icon, available, gap) {
    let left = available.x, top = available.y;
    let right = available.x + available.width, bottom = available.y + available.height;
    if (edge === "bottom") {
        bottom = icon.y - gap;
    } else if (edge === "top") {
        top = icon.y + icon.height + gap;
    } else if (edge === "left") {
        left = icon.x + icon.width + gap;
    } else if (edge === "right") {
        right = icon.x - gap;
    }
    const w = Math.min(width, right - left);
    const h = Math.min(height, bottom - top);
    const clamp = (value, low, high) => Math.round(Math.max(low, Math.min(value, high)));

    let x = icon.x + icon.width / 2 - w / 2;
    let y = icon.y + icon.height / 2 - h / 2;
    if (mode === 1) {
        x = available.screenX + available.screenWidth / 2 - w / 2;
        y = bottom - h;
    } else if (edge === "top") {
        y = top;
    } else if (edge === "bottom") {
        y = bottom - h;
    } else if (edge === "left") {
        x = left;
    } else if (edge === "right") {
        x = right - w;
    } else {
        y = icon.y - h >= top ? icon.y - h : icon.y + icon.height;
    }
    return { x: clamp(x, left, right - w), y: clamp(y, top, bottom - h), width: w, height: h };
}

function shellQuote(text) {
    return "'" + String(text).replace(/'/g, "'\\''") + "'";
}

// Starts a command that survives plasmashell: in its own systemd scope when
// there is one. Returns at once, so the same command can be run again.
function detached(command, delay) {
    const script = (delay ? "sleep " + delay + "; " : "") + 'cd "$HOME"; '
        + "if systemd-run --user --scope --quiet --collect true 2>/dev/null; "
        + 'then exec systemd-run --user --scope --quiet --collect --slice=app.slice sh -c "$1"; '
        + 'else exec sh -c "$1"; fi';
    return "setsid -f sh -c " + shellQuote(script) + " sh " + shellQuote(command) + " </dev/null >/dev/null 2>&1";
}

// --- Commands typed in the search field ----------------------------------
// "t:htop" runs htop in a terminal, ":foo" runs foo without one, as in
// AppGrid. Returns null for any other text.
function parseCommand(text) {
    const typed = String(text || "").replace(/^\s+/, "");
    if (typed.startsWith("t:")) {
        return { mode: "terminal", command: typed.substring(2).trim() };
    }
    if (typed.startsWith(":")) {
        return { mode: "run", command: typed.substring(1).trim() };
    }
    return null;
}

// The shell a typed command runs in: the one chosen, or the user's own.
function commandShell(shell) {
    return shell ? shellQuote(shell) : '"${SHELL:-/bin/sh}"';
}

// Runs `command` in a terminal that stays open until Enter is pressed.
// `terminal` is a command line ("konsole", "ghostty --flag"); empty is the
// default terminal of Plasma, and Konsole when there is none. Like
// KTerminalLauncherJob, it is given `-e` and the program to run.
function inTerminal(terminal, shell, command, prompt) {
    const inner = commandShell(shell) + " -c " + shellQuote(command)
        + '; printf "\\n%s " ' + shellQuote(prompt) + "; read -r _ || :";
    const term = terminal ? shellQuote(terminal)
        : '"$(kreadconfig6 --group General --key TerminalApplication 2>/dev/null)"';
    // eval, because the terminal is a command line; the program is in $C
    // and is expanded only once, so nothing in it is read as shell syntax
    return "C=" + shellQuote(inner) + "; T=" + term + '; [ -n "$T" ] || T=konsole; '
        + "eval \"exec $T\"' -e sh -c \"$C\"'";
}

function withoutTerminal(shell, command) {
    return commandShell(shell) + " -c " + shellQuote(command);
}
