@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>nul
title Motargem - Ctrl+C+C
set "DIR=%~dp0"
set "AHKDIR=%DIR%ahk"
set "EXE=%AHKDIR%\AutoHotkey64.exe"
set "SCRIPT=%DIR%ctrlcc.ahk"
set "BASE=https://ziadreda-study.github.io/motargem"
set "ZIP=%TEMP%\ahk-v2-%RANDOM%.zip"

echo.
echo   Motargem - Ctrl+C+C
echo   ------------------
echo.

if exist "%EXE%" goto have_ahk
echo   [1/3] Downloading AutoHotkey v2 portable (about 3 MB, no install, no admin)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://www.autohotkey.com/download/ahk-v2.zip' -OutFile '%ZIP%' -UseBasicParsing; exit 0 } catch { exit 1 }"
if errorlevel 1 goto dl_fail

echo   [2/3] Unpacking...
if exist "%AHKDIR%" rd /s /q "%AHKDIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Expand-Archive -LiteralPath '%ZIP%' -DestinationPath '%AHKDIR%' -Force; exit 0 } catch { exit 1 }"
if errorlevel 1 goto dl_fail
if exist "%ZIP%" del "%ZIP%" >nul 2>nul
if not exist "%EXE%" goto dl_fail

:have_ahk
if exist "%SCRIPT%" goto start_it
echo   [3/3] Downloading the hotkey script...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -Uri '%BASE%/ctrlcc.ahk' -OutFile '%SCRIPT%' -UseBasicParsing; exit 0 } catch { exit 1 }"
if errorlevel 1 goto dl_fail
if not exist "%SCRIPT%" goto dl_fail

:start_it
echo   Starting...
start "" "%EXE%" "%SCRIPT%"
timeout /t 3 >nul
echo.
echo   Done. Motargem is running in the tray (green H icon near the clock).
echo   Select text anywhere and press Ctrl+C twice.
echo   To stop it: right-click the green H icon, then Exit.
echo.
timeout /t 8 >nul
exit /b 0

:dl_fail
if exist "%ZIP%" del "%ZIP%" >nul 2>nul
if exist "%AHKDIR%" rd /s /q "%AHKDIR%" >nul 2>nul
echo.
echo   Something went wrong while downloading.
echo   Check the internet connection, then run this file again.
echo.
pause
exit /b 1
