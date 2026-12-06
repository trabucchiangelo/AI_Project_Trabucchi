@echo off
rem Double-click: verify the saved final run (until it exists: the dry run). No model needed.
rem From a terminal in this folder: .\RUN.cmd verify, demo, dry or full (see code\README.md > Run).
rem Uses the portable Python in code\runtime. demo and full also need the local models, which are not in this folder.
setlocal
set PYTHONDONTWRITEBYTECODE=1
set PYTHONNOUSERSITE=1
set PYTHONUTF8=1
cd /d "%~dp0code"
"%~dp0code\runtime\python\python.exe" -B scripts\launcher.py %*
set EXITCODE=%ERRORLEVEL%
if "%~1"=="" pause
exit /b %EXITCODE%
