@echo off
rem Installs the session tools into .tools\ and checks the starter code.
chcp 65001 >nul
if exist "%~dp0setup.log" move /y "%~dp0setup.log" "%~dp0setup.previous.log" >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  findstr /l /c:"[setup-started]" "%~dp0setup.log" >nul 2>&1 || (
    echo FAIL: Windows blocked the setup script.
    echo Fix: post this message in the Teams chat, then follow your partner's shared screen for now.
  )
)
exit /b %RC%
