// Run with: node tests/test_logic.js
const assert = require("assert");
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const source = fs.readFileSync(path.join(__dirname, "../contents/code/logic.js"), "utf8").replace(".pragma library", "");
const names = [...source.matchAll(/^function (\w+)/gm)].map(m => m[1]);
const L = new Function(source + "; return {" + names.join(",") + "};")();
let count = 0;
const test = (name, f) => { f(); ++count; console.log("ok - " + name); };

test("ids from favorites, usage and search results are the same", () => {
    for (const id of ["applications:org.kde.ark.desktop", "org.kde.ark.desktop",
                      "file:///usr/share/applications/org.kde.ark.desktop"]) {
        assert.strictEqual(L.appId(id), "org.kde.ark.desktop");
    }
    assert.strictEqual(L.appId(undefined), "");
});

test("results are sorted into groups (ids seen on Plasma 6.8)", () => {
    const c = L.classify;
    assert.strictEqual(c("exec:///usr/bin/ark", "file:///usr/share/applications/org.kde.ark.desktop"), "apps");
    assert.strictEqual(c("applications:org.kde.spectacle.desktop?action=RecordScreen", ""), "apps");
    assert.strictEqual(c("krunner_systemsettings_kcm_kscreen", "file:///usr/share/applications/kcm_kscreen.desktop"), "settings");
    assert.strictEqual(c("krunner_sessions_2", ""), "settings");
    assert.strictEqual(c("krunner_keys", ""), "settings");
    assert.strictEqual(c("krunner_placesrunner_file:///home/a/Scaricati", "file:///home/a/Scaricati"), "files");
    assert.strictEqual(c("exec:///usr/bin/ar", ""), "other");
    assert.strictEqual(c("calculator_2+2", ""), "other");
});

test("apps: name first, then keywords; frecency breaks ties", () => {
    const apps = ["KFind", "Mark", "Super Ark", "Artikulate", "Ark"].map(t => ({ title: t, appId: t }));
    assert.deepStrictEqual(L.sortApps(apps, "ar", ["KFind", "Ark"]).map(a => a.title),
        ["Ark", "Artikulate", "Super Ark", "Mark", "KFind"]);
});

test("apps: keyword matches only fill up to 5, unless no name matches", () => {
    const make = list => list.map(t => ({ title: t, appId: t }));
    const keywords = ["B", "C", "D", "E", "F", "G"];
    assert.strictEqual(L.sortApps(make(["Ark"].concat(keywords)), "ar", []).length, 5);
    assert.strictEqual(L.sortApps(make(keywords), "ar", []).length, 6);
    const named = ["Ar1", "Ar2", "Ar3", "Ar4", "Ar5", "Ar6", "Ar7"];
    assert.strictEqual(L.sortApps(make(named.concat(keywords)), "ar", []).length, 7);
});

test("files: recent ones first, no duplicates", () => {
    const files = ["file:///a", "file:///b", "file:///a/", "file:///c"].map(url => ({ url }));
    assert.deepStrictEqual(L.sortFiles(files, ["file:///c"]).map(f => f.url), ["file:///c", "file:///a", "file:///b"]);
});

test("most used: no favorites, no hidden ones, and still N of them", () => {
    const used = L.mostUsed(["a", "b", "c", "d", "e"], ["a"], ["c"], id => id !== "d", 2);
    assert.deepStrictEqual(used, ["b", "e"]);
    assert.deepStrictEqual(L.mostUsed(["a"], [], [], () => true, 0), []);
});

const group = (n, columns) => ({ title: "t", style: "s", columns, items: Array.from({ length: n }, (_, i) => ({ uid: n + ":" + i })) });

test("moving in a list crosses groups and skips empty ones", () => {
    const { items, rows } = L.layout([group(2, 1), group(0, 1), group(1, 1)]);
    assert.deepStrictEqual(rows.map(r => r.kind), ["title", "cells", "cells", "divider", "title", "cells"]);
    assert.strictEqual(L.moveVertically(rows, items, 1, 1), 2);
    assert.strictEqual(L.moveVertically(rows, items, 2, 1), 2);
    assert.strictEqual(L.moveVertically(rows, items, 2, -1), 1);
    assert.strictEqual(L.moveVertically(rows, items, 0, -1), 0);
    assert.strictEqual(L.moveVertically(rows, items, 0, 8), 2);
    assert.strictEqual(L.moveVertically([], [], -1, 1), -1);
});

test("moving in a grid keeps the column", () => {
    const { items, rows } = L.layout([group(5, 3), group(4, 3)]);
    assert.strictEqual(L.moveVertically(rows, items, 2, 1), 4);
    assert.strictEqual(L.moveVertically(rows, items, 1, 2), 6);
    assert.strictEqual(L.moveVertically(rows, items, 8, -1), 5);
});

test("Tab goes around the groups", () => {
    const { items } = L.layout([group(2, 1), group(3, 1)]);
    assert.strictEqual(L.moveToGroup(items, 1, 1), 2);
    assert.strictEqual(L.moveToGroup(items, 4, 1), 0);
    assert.strictEqual(L.moveToGroup(items, 0, -1), 2);
    assert.strictEqual(L.moveToGroup([], -1, 1), -1);
});

test("paths", () => {
    assert.strictEqual(L.tidyPath("file:///home/a/Due%20parole/", "/home/a"), "~/Due parole");
    assert.strictEqual(L.tidyPath("file:///home/ab", "/home/a"), "/home/ab");
    assert.strictEqual(L.tidyPath("file:///", ""), "/");
    assert.strictEqual(L.tidyPath("file:///100%", ""), "/100%");
});

const screen = (x, y, width, height, sx = x, sw = width) => ({ x, y, width, height, screenX: sx, screenWidth: sw });

// Measured on a 60 px floating panel: the icon is 12 px inside the space it reserves
test("popup aligned with the icon, on each edge, as far from it on all of them", () => {
    const at = (x, y) => ({ x, y, width: 36, height: 36 });
    const bottom = screen(0, 0, 1920, 1140);
    assert.deepStrictEqual(L.place(0, "bottom", 680, 860, at(942, 1152), bottom, 4), { x: 620, y: 288, width: 680, height: 860 });
    assert.strictEqual(L.place(0, "bottom", 680, 860, at(16, 1152), bottom, 4).x, 0);
    assert.strictEqual(L.place(0, "bottom", 680, 860, at(1868, 1152), bottom, 4).x, 1240);
    assert.strictEqual(L.place(0, "top", 680, 860, at(16, 12), screen(0, 60, 1920, 1140), 4).y, 52);
    assert.deepStrictEqual(L.place(0, "left", 680, 860, at(12, 16), screen(60, 0, 1860, 1200), 4), { x: 52, y: 0, width: 680, height: 860 });
    assert.strictEqual(L.place(0, "right", 680, 860, at(1872, 500), screen(0, 0, 1860, 1200), 4).x, 1188);
});

test("popup at the bottom center, whatever the panel's edge", () => {
    const at = (x, y) => ({ x, y, width: 36, height: 36 });
    assert.deepStrictEqual(L.place(1, "bottom", 680, 860, at(16, 1152), screen(0, 0, 1920, 1140), 4), { x: 620, y: 288, width: 680, height: 860 });
    assert.deepStrictEqual(L.place(1, "top", 680, 860, at(16, 12), screen(0, 60, 1920, 1140), 4), { x: 620, y: 340, width: 680, height: 860 });
    // Centered on the screen, not on what's left of it by a panel on one side
    assert.strictEqual(L.place(1, "left", 680, 860, at(12, 16), screen(60, 0, 1860, 1200, 0, 1920), 4).x, 620);
    // Second screen
    assert.strictEqual(L.place(1, "bottom", 680, 860, at(1936, 1152), screen(1920, 0, 1920, 1140), 4).x, 2540);
});

test("the gap doesn't depend on the space the panel reserves; small screens fit", () => {
    const icon = { x: 0, y: 1152, width: 36, height: 36 };
    for (const height of [1200, 1140, 1100]) {
        assert.strictEqual(L.place(1, "bottom", 680, 860, icon, screen(0, 0, 1920, height), 4).y, 288);
    }
    assert.deepStrictEqual(L.place(1, "bottom", 680, 860, { x: 0, y: 704, width: 36, height: 36 }, screen(0, 0, 600, 692), 4),
        { x: 0, y: 0, width: 600, height: 700 });
});

test("commands get to the shell as they were typed", () => {
    const tricky = `printf '%s' "it's $((1+1)) \\\\ ok"`;
    const out = execFileSync("sh", ["-c", "sh -c " + L.shellQuote(tricky)], { encoding: "utf8" });
    assert.strictEqual(out, execFileSync("sh", ["-c", tricky], { encoding: "utf8" }));
    const file = path.join(require("os").tmpdir(), "blackbird-test-" + process.pid);
    const start = Date.now();
    execFileSync("sh", ["-c", L.detached(`sleep 1; echo "it's done" > ${file}`)]);
    assert.ok(Date.now() - start < 900, "it has to return at once");
    execFileSync("sleep", ["2.5"]);
    assert.strictEqual(fs.readFileSync(file, "utf8"), "it's done\n");
    fs.unlinkSync(file);
});

test("t: and : are commands, everything else a search", () => {
    assert.deepStrictEqual(L.parseCommand("t: htop "), { mode: "terminal", command: "htop" });
    assert.deepStrictEqual(L.parseCommand("  :kate a.txt"), { mode: "run", command: "kate a.txt" });
    assert.deepStrictEqual(L.parseCommand("t:"), { mode: "terminal", command: "" });
    assert.strictEqual(L.parseCommand("ark"), null);
    assert.strictEqual(L.parseCommand("type: x"), null);
});

test("a command reaches the terminal as it was typed", () => {
    const os = require("os");
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), "blackbird-term-"));
    // A terminal that takes -e like Konsole, and records what it was given
    const term = path.join(dir, "my term");
    fs.writeFileSync(term, '#!/bin/sh\n[ "$1" = "--flag" ] && shift\n[ "$1" = "-e" ] || exit 9\nshift\n"$@" < /dev/null > "$(dirname "$0")/screen"\n');
    fs.chmodSync(term, 0o755);
    const out = path.join(dir, "out");
    const tricky = `printf '%s' "it's $((1+1)) \\\\ ok" > '${out}'`;
    execFileSync("sh", ["-c", L.inTerminal(L.shellQuote(term) + " --flag", "/bin/sh", tricky, "[Premi Invio]")]);
    assert.strictEqual(fs.readFileSync(out, "utf8"), execFileSync("sh", ["-c", tricky.replace(/ > .*/, "")], { encoding: "utf8" }));
    assert.strictEqual(fs.readFileSync(path.join(dir, "screen"), "utf8"), "\n[Premi Invio] ");
    execFileSync("sh", ["-c", L.withoutTerminal("", `echo ran > '${out}'`)]);
    assert.strictEqual(fs.readFileSync(out, "utf8"), "ran\n");
    fs.rmSync(dir, { recursive: true });
});

console.log(count + " tests passed");
