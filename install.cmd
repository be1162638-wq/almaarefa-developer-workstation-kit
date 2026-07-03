@echo off
setlocal
cd /d "%~dp0"

:menu
cls
echo Almaarefa Developer Workstation Kit v1.1.0
echo.
echo This kit installs or checks developer workstation tools only.
echo It does not install Almaarefa ERP, PostgreSQL Server, databases, or VPS components.
echo.
echo 1. Audit only
echo 2. Install Core Developer Tools
echo 3. Install Full Developer Tools
echo 4. Update installed tools
echo 5. Verify safety scope
echo 6. Package release ZIP
echo 7. Check latest GitHub release
echo 8. Open GitHub download page
echo 9. Exit
echo.
set /p choice=Choose an option [1-9]: 

if "%choice%"=="1" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\audit_tools.ps1" & pause & goto menu
if "%choice%"=="2" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install_core_tools.ps1" & pause & goto menu
if "%choice%"=="3" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install_full_tools.ps1" & pause & goto menu
if "%choice%"=="4" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\update_tools.ps1" & pause & goto menu
if "%choice%"=="5" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\verify_scope.ps1" & pause & goto menu
if "%choice%"=="6" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\package_release.ps1" & pause & goto menu
if "%choice%"=="7" call "%~dp0check_latest.cmd" & pause & goto menu
if "%choice%"=="8" start "" "https://github.com/be1162638-wq/almaarefa-developer-workstation-kit/releases/latest" & goto menu
if "%choice%"=="9" exit /b 0

echo Invalid option.
pause
goto menu
