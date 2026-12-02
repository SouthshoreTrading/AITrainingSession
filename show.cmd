@echo off
call "%~dp0tools\node.cmd" "%~dp0tools\show.ts" %*
exit /b %ERRORLEVEL%
