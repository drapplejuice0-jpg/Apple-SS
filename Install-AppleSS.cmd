@echo off
setlocal
set "SRC=%~dp0"
set "DEST=%LOCALAPPDATA%\AppleSS"
if not exist "%SRC%AppleSS.ps1" (
  echo AppleSS.ps1 was not found.
  echo Extract AppleSS-v5.zip first, then run Install-AppleSS.cmd from the extracted folder.
  pause
  exit /b 1
)
if not exist "%DEST%" mkdir "%DEST%"
copy /y "%SRC%AppleSS.ps1" "%DEST%\AppleSS.ps1" >nul
copy /y "%SRC%Start-AppleSS.cmd" "%DEST%\Start-AppleSS.cmd" >nul
copy /y "%SRC%AppleSS-README.txt" "%DEST%\AppleSS-README.txt" >nul
start "" "%DEST%\Start-AppleSS.cmd"
endlocal
