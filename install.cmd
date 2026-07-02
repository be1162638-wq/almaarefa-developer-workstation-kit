@echo off
setlocal
cd /d "%~dp0"

:menu
cls
echo Almaarefa Developer Workstation Kit
echo.
echo 1. Audit only
echo 2. Install Core Developer Tools
echo 3. Install Full Developer Tools
echo 4. Update installed tools
echo 5. Verify safety scope
echo 6. Package release ZIP
echo 7. Exit
echo.
set /p choice=Choose an option: 

if "%choice%"=="1" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\audit_tools.ps1"
  pause
  goto menu
)
if "%choice%"=="2" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install_core_tools.ps1" -Install
  pause
  goto menu
)
if "%choice%"=="3" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install_full_tools.ps1" -Install
  pause
  goto menu
)
if "%choice%"=="4" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\update_tools.ps1"
  pause
  goto menu
)
if "%choice%"=="5" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\verify_scope.ps1"
  pause
  goto menu
)
if "%choice%"=="6" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\package_release.ps1"
  pause
  goto menu
)
if "%choice%"=="7" (
  exit /b 0
)

echo Invalid option.
pause
goto menu
