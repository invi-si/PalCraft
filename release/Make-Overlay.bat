@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0PalCraft-Tools.ps1" -Mode Overlay %*
set "result=%errorlevel%"
if not "%result%"=="0" echo Check the PalCraft install log in your TEMP folder.
pause
exit /b %result%
