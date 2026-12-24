# BlackBird Launcher

> [!WARNING]
> **AI slop, for personal use.** Almost all of the code was written by an AI model, following my
> directions. The launcher is made for my PC (Fedora atomic, KDE Plasma 6) and comes with no
> guarantees: no support, no roadmap, it may change or disappear. If you use it, you do so at your
> own risk. It is not the original project: for FairyWren App Menu's issues, go to that one, not this.

A search-first application launcher for KDE Plasma 6, made for Moissanite.

It starts from [FairyWren App Menu](https://gitlab.com/FreshDoctor/fairywren-app-menu) by FreshDoctor (GPL-3.0-or-later), itself based on [Tahoe Launcher](https://github.com/EliverLara/TahoeLauncher). The way its window is opened as a Plasma dialog of its own and its Kicker models come from there, and `ActionMenu.qml` and `tools.js` are its files. The search commands and the icon movements come from [AppGrid](https://github.com/xarbit/plasma6-applet-appgrid) by xarbit (GPL-2.0-or-later). The custom actions follow the idea of [kMenu](https://github.com/51n7/kMenu) by 51n7 (text, icon and command); none of its code is used. License: GPL-3.0-or-later.

## Features

- **Search** (KRunner, through Milou) in groups: applications, files and folders, settings and actions, then the other runners. Apps that match by name come first, then those that match by keyword; the most used win ties. If any app matches by name, keyword-only matches just fill the group up to 5.
- **Favorites** shared with the other launchers: drag to reorder, or drag an app onto them. The context menu does the same.
- **Most used apps**, by frecency, without the favorites: from none to 10, in the settings.
- **Pin to Task Manager** from an app's context menu, and unpin from there too. It works with any task manager in the same panel that takes launchers (Plasma's own, Fancy Tasks NG and the like), not just the ones Kicker knows.
- **Folders**: your own list, plus the places you added to Dolphin.
- **Quick actions**: any number, each with its text, icon and action (a built-in one or any command), in line with the session controls.
- **Favorites and session bar** on the left or at the bottom.
- **Position**: aligned with the launcher icon, or at the bottom center of the screen.
- **Commands** in the search field, as in [AppGrid](https://github.com/xarbit/plasma6-applet-appgrid): `t:htop` runs htop in a terminal that stays open until Enter, `:kate notes.txt` runs a command without one. The terminal has to take `-e` as Konsole does; the default is Plasma's own, and another one can be set.
- **Background opacity**, from 30% to 100%, with what is behind the menu blurred by KWin. The blur needs the small QML plugin in `plugin/`, which comes with the package; installed with kpackagetool6 alone, the menu is the same but unblurred.
- **Icons that move** when the pointer reaches them, in the list and in the grid: shake, bounce, pop or spin, and optionally all together when the menu opens. The idea and the movements come from AppGrid. None of them runs with Plasma's animations turned off.
- All colors come from the color scheme and change with it. Secondary text is kept at 4.5:1 or more, as far as the scheme's own text color allows.

## Install

**With the plugin** (for the blur), as a package. `packaging/blackbird-launcher.spec` builds the RPM (for COPR too), or by hand:

```bash
cmake -B build -DCMAKE_INSTALL_PREFIX=/usr
```

```bash
cmake --build build && sudo cmake --install build
```

It needs CMake, extra-cmake-modules, a C++ compiler and the development files of Qt 6 (Gui, Qml) and KWindowSystem. On Fedora atomic, build in a toolbox and layer the RPM.

**Without it**, QML only:

```bash
kpackagetool6 -t Plasma/Applet -i BlackBird-Launcher
```

To update, use `-u` instead of `-i`. After either one, restart Plasma (it caches QML): `systemctl --user restart plasma-plasmashell`. A copy installed with kpackagetool6 (in `~/.local`) comes before the package's.

Then right-click the launcher in the panel → **Show Alternatives…** → **BlackBird Launcher**.

## Keyboard

| Key | Action |
| --- | --- |
| Any character | Searches, wherever the focus is |
| ↑ ↓, Page Up/Down | Move (← → too in the grid and in the bottom bar) |
| Tab, Shift+Tab | Next or previous column; next or previous group during a search |
| F6, Shift+F6 | Next or previous column, during a search too |
| Enter | Open |
| Menu, Shift+F10 | Context menu |
| Ctrl+1…9 | Open that favorite |
| Esc | Clear the search, then close |

## Notes

- **Custom commands** run with `sh` from your home folder, in a systemd scope of their own when possible, so they survive a Plasma restart.
- **Switch Theme** goes between a light and a dark color scheme, and saves the one it leaves, so schemes made by Matugen come back. To run Matugen itself, use a custom command.
- **With a different number of quick actions and session controls**, both blocks take the space of the longer one, so the dividers and the first rows stay in line. This can be turned off.

## Development

```bash
node tests/test_logic.js
```

```bash
sh translate/build.sh
```

The plugin is only `BlurBehind` (`plugin/blurbehind.cpp`); the menu creates it only if it is installed. Sizes are only in `contents/ui/lib/Metrics.qml`. A new key in `contents/config/main.xml` also has to be added to `contents/ui/ConfigPage.qml`.
