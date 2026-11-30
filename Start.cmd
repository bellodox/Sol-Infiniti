@echo off
setlocal
cd /d "%~dp0"
if /i "%~1"=="--solo" goto solo
if not exist "%~dp0index.html" goto missing
if not exist "%~dp0Start-Local-OSG.ps1" goto fallback
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start-Local-OSG.ps1" %*
set "RESULT=%ERRORLEVEL%"
if "%RESULT%"=="0" exit /b 0
if not "%~1"=="" goto diagnostic_error
:fallback
echo.
echo Shared OSG startup failed. Opening offline solo play instead.
echo Your OSG world has not been replaced by a fallback database.
:solo
if not exist "%~dp0index.html" goto missing
start "" "%~dp0index.html"
if errorlevel 1 goto browser_error
echo.
echo Solo game: %~dp0index.html
echo If the browser did not open, open index.html in your browser.
if /i "%~1"=="--solo" exit /b 0
pause
exit /b 0
:missing
echo Missing index.html. Extract the entire ZIP before starting.
pause
exit /b 1
:browser_error
echo Browser launch failed. Open index.html manually in your browser.
pause
exit /b 1
:diagnostic_error
echo OSG command failed. Read the error above.
pause
exit /b %RESULT%
