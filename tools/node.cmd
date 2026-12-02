@echo off
rem Runs the session's own Node.js (installed by setup into .tools\).
chcp 65001 >nul
set "ROOT=%~dp0.."
if not exist "%ROOT%\.tools\node\node.exe" (
  echo FAIL: The session tools are not installed yet.
  echo Fix: run setup first.
  exit /b 1
)
if exist "%ROOT%\.tools\git\cmd\git.exe" set "PATH=%ROOT%\.tools\git\cmd;%PATH%"
set "PATH=%ROOT%\.tools\node;%PATH%"
"%ROOT%\.tools\node\node.exe" --disable-warning=ExperimentalWarning %*
exit /b %ERRORLEVEL%
