@echo off
setlocal
set "SCRIPT=%~dp0AppleSS.ps1"
if not exist "%SCRIPT%" (
  echo AppleSS.ps1 was not found next to this launcher.
  echo Put Start-AppleSS.cmd and AppleSS.ps1 in the same folder.
  pause
  exit /b 1
)
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%SCRIPT%"
if errorlevel 1 (
  echo AppleSS exited with an error.
  pause
)
endlocal
