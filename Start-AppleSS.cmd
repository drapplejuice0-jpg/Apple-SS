@echo off
setlocal
set "SCRIPT=%~dp0AppleSS.ps1"
if not exist "%SCRIPT%" (
  echo AppleSS.ps1 was not found beside this launcher.
  pause
  exit /b 1
)
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%SCRIPT%"
if errorlevel 1 pause
