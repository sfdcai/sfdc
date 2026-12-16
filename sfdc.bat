@echo off
REM Double-click to keep this PC awake. Close the window to stop.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0sfdc.ps1" %*
