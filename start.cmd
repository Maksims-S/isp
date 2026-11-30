@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0lab\scripts\Start-Lab.ps1" %*
exit /b %errorlevel%
