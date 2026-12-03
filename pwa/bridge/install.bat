@echo off
rem PUSAN MART card reader - Windows installer (double-click to install, nothing else to press).
rem Run it from the account that uses the Mart/Office/Cafe screen. It does NOT need "Run as administrator":
rem it installs for the signed-in user (%LOCALAPPDATA%\PusanMartBridge) and starts at every sign-in.
rem Needs internet. Undo: uninstall.cmd, or the uninstall line on smeag-estore.vercel.app/bridge
setlocal
title PUSAN MART card reader - install
echo.
echo   ============================================
echo     PUSAN MART card reader program
echo     Installing for user: %USERNAME%
echo   ============================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -c "[Net.ServicePointManager]::SecurityProtocol='Tls12';$b='https://smeag-estore.vercel.app/bridge';irm $b/install.ps1|iex"
if errorlevel 1 (
  echo.
  echo   Could not install. Check the internet connection.
  echo   If PowerShell is blocked on this PC, ask this PC's administrator to allow it.
  echo.
  pause
  exit /b 1
)
endlocal
