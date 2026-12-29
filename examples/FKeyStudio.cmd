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
