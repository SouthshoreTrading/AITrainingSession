@echo off
call "%~dp0tools\node.cmd" "%~dp0tools\check.ts" %*
exit /b %ERRORLEVEL%
