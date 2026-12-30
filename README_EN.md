# PlugLaunch

Shared components in one place, loaded at launch.

[繁體中文](README.md)

## What it is

PlugLaunch is a portable Windows launcher. Keep shared components (.NET runtimes, UCRT, VC++ libraries, Java, Python, FFmpeg, and so on) in one `PlugLaunch` folder. Each app gets a small config file naming the components it needs; PlugLaunch puts them on PATH for that launch, sets the environment variables they need, and starts the app.

- One copy of each component, shared by every app
- No installation, no system PATH changes; variables affect only the launched app
- Relative paths throughout, so the whole portable folder can move to another drive or be renamed
- Adding a component needs no script: drop the folder in, list its name

## Layout

```
portable\
  PlugLaunch\            the whole system in one folder
    run.cmd              engine, do not edit
    modules\             optional custom module scripts
    runtimes\            shared components, one folder each (or flat, see below)
      UCRT\
      dotnet8\
      dotnet9\
      vcredist\
  FKeyStudio\            app folder, next to PlugLaunch
    FKeyStudio.exe
    FKeyStudio.cmd       config, next to the exe (.cmd visible or .vbs silent)
  ChalkLayer\
    ChalkLayer.exe
    ChalkLayer.cmd       (or ChalkLayer.vbs, silent)
  RootConfig.cmd        alternative: config in the root (or RootConfig.vbs, silent)
  examples\              config examples (ChalkLayer / FKeyStudio / RootConfig, .cmd and .vbs each)
```

Component folders can live in either place, or mixed:

- Flat: `PlugLaunch\dotnet8\`
- Categorized: `PlugLaunch\runtimes\dotnet8\`

## Quick start

1. Put the `PlugLaunch` folder in your portable root, next to your app folders.
2. Put components in `PlugLaunch\` or `PlugLaunch\runtimes\`, e.g. UCRT DLLs in `PlugLaunch\runtimes\UCRT\`.
3. Copy a config from `examples\` into the app folder, rename it after the app (e.g. `FKeyStudio.cmd`, or the silent `FKeyStudio.vbs`), and edit only the top lines.
4. Run the config; the app starts with its components loaded.

## Config file

The config sits next to the exe, in .cmd (visible) or .vbs (silent, see "Silent launch" below) form. The .cmd form edits only the top three lines:

```bat
@echo off
rem Put this file (renamed FKeyStudio.cmd) next to FKeyStudio.exe.
rem MODULES=ucrt auto-loads PlugLaunch\UCRT or
rem PlugLaunch\runtimes\UCRT, whichever exists (flat wins).

rem ===== Edit only these three lines =====
set "APP=FKeyStudio.exe"
set "MODULES=ucrt"
set "ROOT=..\"

rem ===== Do not edit below =====
rem ROOT = relative path from this folder back to the portable root
rem (the folder containing PlugLaunch\). Examples:
rem   app folder next to PlugLaunch\ : ROOT=..\
rem   config in the portable root    : ROOT=.\
rem   app two levels deep            : ROOT=..\..\
if not defined ROOT set "ROOT=..\"
if not "%ROOT:~-1%"=="\" set "ROOT=%ROOT%\"
set "CONFIG_DIR=%~dp0"
call "%~dp0%ROOT%PlugLaunch\run.cmd" %*
```

- `APP`: exe to launch, relative to the config folder (subfolders allowed)
- `MODULES`: component names, space-separated, e.g. `MODULES=ucrt vcredist`
- `ROOT`: relative path from the app folder back to the portable root (the folder containing `PlugLaunch`)

| App location | ROOT |
|---|---|
| App folder next to PlugLaunch | `..\` |
| Config in the portable root | `.\` |
| App two levels deep (e.g. `apps\ChalkLayer\`) | `..\..\` |

A missing trailing backslash is added automatically. Never name the variable `PATH`; that is the system search path, and overwriting it breaks tool and DLL lookup. Name component folders `dotnet8`, not `.net8`; a leading dot invites hidden-folder, sorting, and archiving trouble.

The working directory defaults to the exe folder; add `set "WORKDIR=somefolder"` (relative to the app folder) to change it.

## Auto-load rules

`MODULES` holds plain names. For each name the engine looks in order:

1. `PlugLaunch\modules\<name>.cmd` (optional custom script; runs instead of auto-load)
2. `PlugLaunch\<name>\` (flat, checked first)
3. `PlugLaunch\runtimes\<name>\` (categorized)

The folder found goes to the front of PATH (its `bin\` subfolder too, if present). Auto-detection:

- `dotnet.exe` inside sets `DOTNET_ROOT` (.NET 8, 9, 10, ...)
- `bin\java.exe` inside sets `JAVA_HOME`

Modules load in `MODULES` order; each prepends itself to PATH, so later modules end up earlier in PATH. Put the higher-priority one last when DLL names collide.

If a name exists in both places, the flat folder wins and the engine prints a `[WARN]` so a stale second copy does not confuse things; keep only one. `modules` and `runtimes` are reserved names.

A missing module, a dotnet folder without `dotnet.exe`, or a UCRT folder without `ucrtbase.dll` stops the launch with an error naming the expected path.

## Adding a component

No script needed. Adding .NET 10 takes two steps:

1. Extract the .NET 10 Runtime zip and Desktop Runtime zip, merged, into `PlugLaunch\dotnet10\` or `PlugLaunch\runtimes\dotnet10\`
2. Write `set "MODULES=dotnet10"` in the app config

Java, Python, Node, Go, PHP, FFmpeg, Git, 7-Zip, and the like work the same way.

## .NET notes

- Only framework-dependent builds need this; self-contained builds carry their runtime.
- A `dotnet8`-style folder needs both the .NET Runtime zip and the .NET Desktop Runtime zip extracted into it, merged (WinForms/WPF need the latter). Do not use the installer. A missing `dotnet.exe` is reported at launch.
- Load only one dotnet module per app (`DOTNET_ROOT` holds one value; `dotnet8 dotnet9` together means the later wins).
- .NET 8/9/10 do not support Windows 7, and a portable runtime does not change that; the .NET modules are for install-free use on Windows 10/11. On Windows 7, the UCRT module serves native apps such as AutoHotkey.

## Silent launch (.vbs config)

A .cmd config flashes a console window; the script cannot hide it (Windows opens the window before the first line runs). For a fully silent start, use a .vbs config instead: the settings live in the .vbs, which passes them as environment variables and calls `PlugLaunch\run.cmd` directly. No .cmd config and no conversion script needed. The chain is `ChalkLayer.vbs -> PlugLaunch\run.cmd -> ChalkLayer.exe`.

Copy a .vbs example from `examples\` into the app folder and edit only the top four lines:

```vbs
' ===== Edit only these four lines =====
APP = "ChalkLayer.exe"
MODULES = "dotnet8"
ROOT = "..\"
HIDE = 1
```

`APP` / `MODULES` / `ROOT` mean the same as in the .cmd config; `HIDE = 1` is silent, `HIDE = 0` shows the window for debugging. Errors in silent mode never hang: the engine skips pause, returns an error code, and the .vbs shows a MsgBox telling you to set HIDE = 0 to see the error. Module loading (auto-load and `modules\` custom scripts) is unchanged; keep interactive commands (`pause`, `set /p`, `choice`) out of custom modules, they would hang in the hidden window. Keep .vbs files plain ASCII with no non-English comments (VBScript reads the system codepage, UTF-8 text garbles).

## Custom modules

Only when a component needs special environment variables: copy `PlugLaunch\modules\_template.cmd.txt` to `PlugLaunch\modules\<name>.cmd` and adapt it. Its presence replaces auto-load for that name.

## Migrating from the old plugins\ layout

1. Put the `PlugLaunch` folder in the portable root.
2. Move the contents of the old `plugins\UCRT`, `dotnet8`, `dotnet9`, and `vcredist` into same-named folders under `PlugLaunch\` (flat) or `PlugLaunch\runtimes\` (categorized). Pick one place per component.
3. Switch each app config to the new format (top three lines `APP`, `MODULES`, `ROOT`, fixed section below as in the examples). The `APP` and `MODULES` values stay the same.
4. Once everything runs, delete the old `plugins\` folder and the old module scripts (`ucrt.cmd`, `dotnet8.cmd`, ...); auto-load replaces them.

## Notes

- DLLs next to the exe win over PATH components. A stale same-named DLL beside the app makes a module look ineffective; remove it.
- `.cmd` files are plain ASCII (valid UTF-8), no BOM, CRLF line endings. The repo `.gitattributes` keeps `.cmd` and `.txt` files at CRLF.
- PATH and environment changes apply to the launched app only; nothing is left behind when it closes.

## Version history

- 1.0.1 (2026-12-30): Silent .vbs config (settings in the .vbs, calls run.cmd directly, HIDE switch, MsgBox on error instead of hanging); ChalkLayer.vbs / FKeyStudio.vbs examples added.
- 1.0.0 (2026-12-29): First release. Auto-load with flat/categorized lookup, dotnet and Java auto-detection, three-line config format (APP / MODULES / ROOT), bilingual docs and examples.
