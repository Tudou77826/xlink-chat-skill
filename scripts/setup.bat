@echo off
setlocal enabledelayedexpansion
rem xlink-chat setup (double-click to run)
set "CONFIG=%USERPROFILE%\.xlink\config.json"
set "SKILLDIR=%~dp0.."
set "DEFAULT_URL=wss://39.108.107.148/xlink-ws/"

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

rem migrate + uniquify + tlsInsecure: single PS script file is most robust
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0migrate-config.ps1" -Config "%CONFIG%" -DefaultUrl "%DEFAULT_URL%"

echo.
echo [xlink-chat] READY. Run bin\xlink-client.exe (double-click) or just ask opencode to use xlink-chat.
pause
