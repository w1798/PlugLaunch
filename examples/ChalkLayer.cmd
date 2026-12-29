@echo off
rem .NET 8 app: config next to the exe in ChalkLayer\.
rem MODULES=dotnet8 auto-loads PlugLaunch\dotnet8 or
rem PlugLaunch\runtimes\dotnet8, whichever exists (flat wins).

rem ===== Edit only these three lines =====
set "APP=ChalkLayer.exe"
set "MODULES=dotnet8"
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
