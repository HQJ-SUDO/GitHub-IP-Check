@echo off
setlocal
cd /d "%~dp0"
echo Testing GitHub IPs, please wait...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0github-ip.ps1"
if errorlevel 1 (
  echo.
  echo Script exited with an error. Check the message above.
  pause
)