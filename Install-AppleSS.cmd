@echo off
setlocal
set "DEST=%USERPROFILE%\Downloads\AppleSS"
if not exist "%DEST%" mkdir "%DEST%"
copy /Y "%~dp0AppleSS.ps1" "%DEST%\AppleSS.ps1" >nul
copy /Y "%~dp0Start-AppleSS.cmd" "%DEST%\Start-AppleSS.cmd" >nul
echo AppleSS installed to "%DEST%"
start "" "%DEST%\Start-AppleSS.cmd"
