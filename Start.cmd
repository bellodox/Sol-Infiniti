@echo off
setlocal EnableExtensions
cd /d "%~dp0"
set "HERE=%~dp0"
rem What is installed in this folder decides what Start.cmd offers.
rem   No .mjs file at all: player package, asks for the relay address.
rem   .mjs files and index.html: menu (relay and game, relay only, play elsewhere, solo).
rem   .mjs files and no index.html: relay only.
rem   Some but not all relay files: lists what is missing.
if /i "%~1"=="--solo" goto solo
if not "%~1"=="" goto with_args
dir /b "%HERE%*.mjs" >nul 2>nul
if errorlevel 1 goto player
set "INCOMPLETE="
for %%F in (osg-relay.mjs start-local.mjs launcher-config.mjs zip-reader.mjs source-tree.sha1 Start-Local-OSG.ps1 tests\real-osg-smoke.mjs) do if not exist "%HERE%%%F" (
  echo Relay file missing: %%F
  set "INCOMPLETE=1"
)
if defined INCOMPLETE goto incomplete
if not exist "%HERE%index.html" goto relay_only
:menu
echo.
echo  SpaceXpanse: Sol Infiniti
echo.
echo    1  Relay and game on this computer
echo    2  Relay only (server side, no game window)
echo    3  Play on another relay
echo    4  Solo, offline
echo    0  Quit
echo.
choice /c 12340 /n /m "Choose 1-4, or 0 to quit: "
if errorlevel 5 exit /b 0
if errorlevel 4 goto solo
if errorlevel 3 goto player
if errorlevel 2 goto relay_only
set "PSARGS=--mode both"
goto run

:relay_only
set "PSARGS=--mode server"
goto run

:with_args
if not exist "%HERE%Start-Local-OSG.ps1" goto no_relay_files
set "PSARGS=%*"

:run
if not exist "%HERE%Start-Local-OSG.ps1" goto no_relay_files
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%HERE%Start-Local-OSG.ps1" %PSARGS%
set "RESULT=%ERRORLEVEL%"
if "%RESULT%"=="0" exit /b 0
if not "%PSARGS%"=="--mode both" goto diagnostic_error
if not exist "%HERE%index.html" goto diagnostic_error
echo.
echo Relay startup failed. Opening offline solo play instead.
echo Your OSG world has not been replaced by a fallback database.
goto solo

:player
if not exist "%HERE%index.html" goto missing
set "DEFAULT="
if exist "%HERE%relay.txt" set /p DEFAULT=<"%HERE%relay.txt"
echo.
echo  SpaceXpanse: Sol Infiniti
echo.
echo  Type the relay address you were given, for example https://play.example.org
if defined DEFAULT echo  Press Enter to use %DEFAULT%
if not defined DEFAULT echo  Press Enter to play solo, offline.
echo  Type Q to quit.
set "RELAY="
set /p "RELAY=Relay address: "
if not defined RELAY set "RELAY=%DEFAULT%"
if not defined RELAY goto solo
rem The address goes through an environment variable so that no character in it can break the command line.
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$u=$null;$r=$env:RELAY.Trim();if($r -in 'q','quit','0'){exit 3};if(-not [Uri]::TryCreate($r,'Absolute',[ref]$u) -or $u.Scheme -notin 'http','https' -or ($u.Scheme -ne 'https' -and $u.Host -notin 'localhost','127.0.0.1','[::1]') -or $u.UserInfo -or $u.Query -or $u.Fragment){Write-Host 'That is not a valid address. Use a full https:// address such as https://play.example.org';exit 2};$a=$u.GetLeftPart('Path').TrimEnd('/');$f=([Uri](Join-Path $env:HERE 'index.html')).AbsoluteUri+'#relay='+[Uri]::EscapeDataString($a);Start-Process rundll32.exe -ArgumentList 'url.dll,FileProtocolHandler',$f"
set "RESULT=%ERRORLEVEL%"
if "%RESULT%"=="3" exit /b 0
if "%RESULT%"=="2" goto player
if not "%RESULT%"=="0" goto browser_error
echo.
echo The game opened in your browser. Enter your callsign and the access key you were given.
pause
exit /b 0

:solo
if not exist "%HERE%index.html" goto missing
start "" "%HERE%index.html"
if errorlevel 1 goto browser_error
echo.
echo Solo game: %HERE%index.html
echo If the browser did not open, open index.html in your browser.
if /i "%~1"=="--solo" exit /b 0
pause
exit /b 0

:incomplete
echo.
echo This folder has some relay files but not all of them. Extract the entire ZIP again.
if exist "%HERE%index.html" (
  echo You can still play on another relay or solo.
  goto menu_client
)
pause
exit /b 1

:menu_client
echo.
echo    1  Play on another relay
echo    2  Solo, offline
echo    0  Quit
choice /c 120 /n /m "Choose 1-2, or 0 to quit: "
if errorlevel 3 exit /b 0
if errorlevel 2 goto solo
goto player

:no_relay_files
echo This folder has no relay files. Use the full package to run a relay.
pause
exit /b 1

:missing
echo Missing index.html. Extract the entire ZIP before starting.
pause
exit /b 1

:browser_error
echo Browser launch failed. Open index.html manually in your browser.
pause
exit /b 1

:diagnostic_error
echo Relay command failed. Read the error above.
pause
exit /b %RESULT%
