@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\check_latest_release.ps1"
exit /b %ERRORLEVEL%
