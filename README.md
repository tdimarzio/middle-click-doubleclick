# Middle-Click Double-Click (AutoHotkey v2)

Turns your mouse's **middle button into a double-click everywhere except in games**, where it stays a normal middle-click.

Handy if you use the middle button as a double-click shortcut on the desktop and in Explorer, but don't want it interfering with in-game binds.

## How it works

When you press the middle button, the script checks which program is under the mouse cursor.

- If that program's exe lives inside a folder listed in `EXCLUDED_FOLDERS`, or is named in `EXCLUDED_EXES`, the click is left alone (normal middle-click).
- Otherwise the click becomes a double-click.

The default folder list covers common game launchers and stores: Steam (`steamapps`, `SteamLibrary`), Epic Games, Ubisoft, EA / Origin, Battle.net, GOG, Xbox, and Riot Games. Because those launchers install every game into their own folders, you rarely need to list individual games.

## Requirements

- Windows
- [AutoHotkey v2](https://www.autohotkey.com/)

## Install

1. Install AutoHotkey v2.
2. Download `ExplorerMiddleDoubleClick.ahk`.
3. Double-click it to run. Accept the UAC prompt (see *Running elevated* below).

## Configure

Edit the two lists at the top of the script, then reload it (tray icon, then Reload).

```autohotkey
EXCLUDED_FOLDERS := "
(
; one folder name per line
steamapps
Epic Games
...
)"

EXCLUDED_EXES := "
(
; one-off exe names for games outside the folders above
; somegame.exe
)"
```

- One entry per line; blank lines and lines starting with `;` are ignored.
- Folder names match any folder in the exe's path, case-insensitive. No regex escaping needed.
- Use `EXCLUDED_EXES` for games installed outside the folders above, such as emulators or standalone games.
- Add a folder like `Emulators` to `EXCLUDED_FOLDERS` to cover everything under it.

## Running elevated

The script relaunches itself as administrator. Without that, Windows blocks a normal-privilege script from seeing or sending mouse input while an elevated window (Device Manager, Task Manager, admin consoles) is active, so the middle button would stop working whenever one is open.

### Start at login without a UAC prompt

A shortcut in the Startup folder will show a UAC prompt on every login. To avoid it, use Task Scheduler:

1. Open Task Scheduler, choose Create Task.
2. General: check **Run with highest privileges**.
3. Triggers: **At log on** (a 10 second delay helps).
4. Actions: start `C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe` with the script path as the argument, in quotes.

## Performance

The script does nothing until you press the middle button. Each press does one window lookup and one process-path lookup, and results are cached per exe path, so repeat clicks are a cache hit. The one fixed cost is AutoHotkey's low-level mouse hook, which Windows routes mouse events through.

## Caveats

- **Anti-cheat:** some anti-cheat systems dislike global input hooks or AutoHotkey in general. If you play such games, exit the script first (tray icon, then Exit) and use it at your own risk.
- **Lost middle-click features:** outside the excluded apps, middle-click autoscroll and closing browser tabs with the middle button no longer work. Add a browser's folder to `EXCLUDED_FOLDERS` or its exe to `EXCLUDED_EXES` if you want them back there.
- **Launcher matching is broad:** a folder like `Ubisoft` also matches the launcher itself, so middle-click stays normal there. This is harmless.
- **Protected windows:** if Windows won't let the script inspect a window, it leaves the click untouched.

## License

[MIT](LICENSE)
