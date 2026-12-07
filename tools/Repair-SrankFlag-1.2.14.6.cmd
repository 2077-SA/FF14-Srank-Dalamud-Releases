@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0Repair-SrankFlag-1.2.14.6.ps1" (
  echo Repair script missing. Extract all files from the repair ZIP first.
  pause
  exit /b 1
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Repair-SrankFlag-1.2.14.6.ps1"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo Repair failed. Read the error above. No administrator access is required.
) else (
  echo Repair completed. Restart FF14 and enable SrankFlag.
)
pause
exit /b %RC%
