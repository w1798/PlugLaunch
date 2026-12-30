@echo off
rem PlugLaunch 1.0.1 engine. Lives in PlugLaunch\ next to modules\ and runtimes\.
rem The app config (.cmd, or .vbs via environment variables) sets
rem APP, MODULES and CONFIG_DIR, then calls this. PLUGLAUNCH_SILENT=1
rem suppresses pause on errors so a hidden launch never hangs.
rem APP is relative to CONFIG_DIR (the app folder).
rem MODULES are plain names (ucrt, dotnet8, dotnet10, java, ...).
rem Lookup order for each name:
rem   1. modules\<name>.cmd   optional custom script, runs instead
rem   2. PlugLaunch\<name>\   flat layout
rem   3. PlugLaunch\runtimes\<name>\   categorized layout
rem Auto-load puts the folder on PATH; dotnet.exe inside also sets
rem DOTNET_ROOT, bin\java.exe also sets JAVA_HOME. Adding a new runtime
rem needs no script: drop the folder in either place, list its name.
setlocal
set "BASE=%~dp0"

if not defined APP (
    echo [ERROR] APP is not set in the app config.
    if not defined PLUGLAUNCH_SILENT pause
    exit /b 1
)

if not defined MODULES goto :modules_done
for %%M in (%MODULES%) do (
    call :load_module %%M
    if errorlevel 1 goto :fail
)
goto :modules_done

:fail
if not defined PLUGLAUNCH_SILENT pause
exit /b 1

:load_module
set "MOD=%~1"
if /i "%MOD%"=="modules" goto :load_reserved
if /i "%MOD%"=="runtimes" goto :load_reserved
if exist "%BASE%modules\%MOD%.cmd" goto :load_custom
set "MOD_DIR=%BASE%%MOD%"
if exist "%MOD_DIR%\" goto :load_found
set "MOD_DIR=%BASE%runtimes\%MOD%"
if exist "%MOD_DIR%\" goto :load_found
goto :load_missing

:load_found
if exist "%BASE%%MOD%\" if exist "%BASE%runtimes\%MOD%\" echo [WARN] %MOD% exists in both PlugLaunch\ and PlugLaunch\runtimes\, using PlugLaunch\%MOD%
if /i "%MOD:~0,6%"=="dotnet" if not exist "%MOD_DIR%\dotnet.exe" goto :load_missing_dotnet
if /i "%MOD%"=="ucrt" if not exist "%MOD_DIR%\ucrtbase.dll" goto :load_missing_ucrt
set "PATH=%MOD_DIR%;%PATH%"
if exist "%MOD_DIR%\bin\" set "PATH=%MOD_DIR%\bin;%PATH%"
if exist "%MOD_DIR%\dotnet.exe" set "DOTNET_ROOT=%MOD_DIR%"
if exist "%MOD_DIR%\dotnet.exe" set "DOTNET_MULTILEVEL_LOOKUP=0"
if exist "%MOD_DIR%\bin\java.exe" set "JAVA_HOME=%MOD_DIR%"
exit /b 0

:load_custom
call "%BASE%modules\%MOD%.cmd"
exit /b %ERRORLEVEL%

:load_reserved
echo [ERROR] %MOD% is a reserved name and cannot be a module.
exit /b 1

:load_missing
echo [ERROR] Module not found: %MOD%
echo         Expected folder: %BASE%%MOD%\
echo                      or: %BASE%runtimes\%MOD%\
exit /b 1

:load_missing_dotnet
echo [ERROR] %MOD% folder exists but dotnet.exe not found:
echo         %MOD_DIR%\
echo         Extract BOTH the .NET Runtime zip and the .NET Desktop
echo         Runtime zip into that folder, merging them.
exit /b 1

:load_missing_ucrt
echo [ERROR] UCRT folder exists but ucrtbase.dll not found:
echo         %MOD_DIR%\
exit /b 1

:modules_done

if defined CONFIG_DIR (
    set "APP_PATH=%CONFIG_DIR%%APP%"
) else (
    set "APP_PATH=%BASE%%APP%"
)

if not exist "%APP_PATH%" (
    echo [ERROR] App not found: %APP_PATH%
    if not defined PLUGLAUNCH_SILENT pause
    exit /b 1
)

for %%F in ("%APP_PATH%") do set "APP_DIR=%%~dpF"
if defined WORKDIR (
    if defined CONFIG_DIR (
        set "APP_DIR=%CONFIG_DIR%%WORKDIR%"
    ) else (
        set "APP_DIR=%BASE%%WORKDIR%"
    )
)

start "" /d "%APP_DIR%" "%APP_PATH%" %*
endlocal
exit /b 0
