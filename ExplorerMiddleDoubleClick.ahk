#Requires AutoHotkey v2.0
#SingleInstance Force

; Run elevated. Without this, Windows stops a normal-privilege script from seeing
; or sending mouse input whenever an elevated window (Device Manager, Task Manager,
; admin consoles...) is active. Costs one UAC prompt per launch; for no prompt at
; login, start it from Task Scheduler with "Run with highest privileges".
if !A_IsAdmin {
    try Run '*RunAs "' A_AhkPath '" "' A_ScriptFullPath '"'
    ExitApp
}

; =============================================================================
; Middle mouse button -> double-click, except inside games.
;
; How it decides: when you press the middle button, the script looks at the
; program under the mouse cursor. If that program's exe sits inside one of the
; folders in EXCLUDED_FOLDERS, or is named in EXCLUDED_EXES, the click is left
; alone (normal middle-click). Otherwise it becomes a double-click.
;
; Edit the two lists below, then reload the script (tray icon -> Reload).
;   - one entry per line
;   - blank lines are ignored
;   - lines starting with ; are comments
; =============================================================================


; ----------------------------- CONFIGURATION ---------------------------------

; Folder names. An exe is excluded if ANY folder in its path matches one of
; these exactly (case-insensitive). No regex escaping needed.
EXCLUDED_FOLDERS := "
(
; --- game launchers / stores ---
steamapps
SteamLibrary
Epic Games
Ubisoft
EA Games
Origin Games
Battle.net
World of Warcraft
Overwatch
Diablo IV
GOG Galaxy\Games
GOG Games
XboxGames
Riot Games

; --- my own folders ---
Emulators
game files
game_archive
)"

; Exe file names, for one-off games that live outside the folders above.
EXCLUDED_EXES := "
(
; somegame.exe
)"


; ------------------------------- SETUP ---------------------------------------
; Runs once at startup. Nothing here executes while you play.

FolderPattern := BuildFolderPattern(ParseList(EXCLUDED_FOLDERS))
ExeNames      := BuildLookup(ParseList(EXCLUDED_EXES))
VerdictCache  := Map()   ; exe path -> true (double-click ok) / false (excluded)


; ------------------------------- HOTKEY --------------------------------------

#HotIf ShouldDoubleClick()
MButton::Click 2
#HotIf


; ---------------------------- DECISION LOGIC ---------------------------------
; Runs on every middle-click, so it stays small: one window lookup, one path
; lookup, then a cache hit for any exe it has already seen.

ShouldDoubleClick() {
    MouseGetPos(, , &window)
    if !window
        return false

    try {
        exePath := WinGetProcessPath(window)
    } catch {
        ; Windows won't let us inspect this window (elevated or protected
        ; process). Fail safe: leave the middle-click untouched.
        return false
    }

    ; Cached by path rather than PID, because Windows reuses PIDs.
    if !VerdictCache.Has(exePath)
        VerdictCache[exePath] := !IsExcluded(exePath)
    return VerdictCache[exePath]
}

IsExcluded(exePath) {
    if FolderPattern != "" && RegExMatch(exePath, FolderPattern)
        return true

    SplitPath exePath, &exeName
    return ExeNames.Has(StrLower(exeName))
}


; ------------------------------ HELPERS --------------------------------------

; Turn a multi-line list into an array, dropping blanks and ; comments.
ParseList(text) {
    entries := []
    loop parse text, "`n", "`r" {
        line := Trim(A_LoopField)
        if line != "" && SubStr(line, 1, 1) != ";"
            entries.Push(line)
    }
    return entries
}

; Build one case-insensitive regex that matches "\<any listed folder>\" in a
; path. Special characters (like the dot in Battle.net) are escaped for you.
BuildFolderPattern(folders) {
    if folders.Length = 0
        return ""

    alternatives := ""
    for folder in folders {
        escaped := RegExReplace(folder, "[\\.+*?^$()\[\]{}|]", "\$0")
        alternatives .= (A_Index = 1 ? "" : "|") . escaped
    }
    return "i)\\(" alternatives ")\\"
}

; Build a lowercase name -> true Map for fast "is this exe listed?" checks.
BuildLookup(names) {
    lookup := Map()
    for name in names
        lookup[StrLower(name)] := true
    return lookup
}