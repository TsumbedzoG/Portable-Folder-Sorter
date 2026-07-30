@echo off
title Portable Folder Sorter
cd /d "%~dp0"

:: Launch PowerShell script bypassing execution restriction in process space (No Admin needed)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Sort-Folders.ps1"

exit