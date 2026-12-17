@echo off
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Rewards.ps1" -Mode Update
if errorlevel 1 pause
