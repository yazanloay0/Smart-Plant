@echo off
REM Double-click to start the SmartPlant AI server (http://127.0.0.1:8000).
REM Close this window (or press Ctrl+C) to stop it.

title SmartPlant backend
cd /d "%~dp0"

REM Make sure Node.js is found even if this window opened before it was installed.
set "PATH=C:\Program Files\nodejs;%PATH%"

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is not installed. Get the LTS version from https://nodejs.org
  pause
  exit /b 1
)

if not exist ".env" (
  echo backend\.env is missing. Copy .env.example to .env and add your keys.
  pause
  exit /b 1
)

if not exist "node_modules" (
  echo Installing packages for the first time...
  call npm install
)

call npm start
pause
