@echo off
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Rewards.ps1" -Mode Launch
if errorlevel 1 pause
