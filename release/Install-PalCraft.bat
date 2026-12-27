@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\PalCraft-Installer.ps1" %*
set "result=%errorlevel%"
if not "%result%"=="0" echo Check the PalCraft install log in your TEMP folder.
if not "%result%"=="0" pause
exit /b %result%
