@echo off
setlocal
set "kanata=kanata_windows_gui_winIOv2_x64.exe"
set "link=%LOCALAPPDATA%\Microsoft\WinGet\Links\%kanata%"
if exist "%link%" set "kanata=%link%"
start "" "%kanata%" --cfg "%USERPROFILE%\.kanata.kbd"
