@echo off
call "%~dp0tools\node.cmd" "%~dp0tools\sync.ts" %*
exit /b %ERRORLEVEL%
