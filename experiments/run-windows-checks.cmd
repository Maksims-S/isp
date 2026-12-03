@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-windows-checks.ps1" %*
exit /b %errorlevel%
