@echo off
if not exist "%~dp0Rewards Setup.ps1" (
  echo Setup files are missing. Extract the entire ZIP and run Install.cmd inside the extracted folder.
  pause
  exit /b 1
)
start "" powershell.exe -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0Rewards Setup.ps1"
