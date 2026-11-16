@echo off
setlocal enabledelayedexpansion
rem xlink-chat setup (double-click to run)
set "CONFIG=%USERPROFILE%\.xlink\config.json"
set "SKILLDIR=%~dp0.."

if not exist "%USERPROFILE%\.xlink" mkdir "%USERPROFILE%\.xlink"

if not exist "%CONFIG%" (
  copy "%SKILLDIR%\templates\config.json" "%CONFIG%" >nul
  echo [xlink-chat] config created: %CONFIG%
) else (
  echo [xlink-chat] config exists: %CONFIG%
)

if not exist "%SKILLDIR%\bin\xlink-client.exe" (
  echo [xlink-chat] ERROR: bin\xlink-client.exe missing
  pause
  exit /b 1
)

rem migrate (old ws config -> github mailbox) + uniquify clientId
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0migrate-config.ps1" -Config "%CONFIG%"

echo.
echo [xlink-chat] READY. Run bin\xlink-client.exe (double-click) or just ask opencode to use xlink-chat.
pause
