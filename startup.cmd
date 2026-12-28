@echo off
setlocal
chcp 65001 >nul
title Hexo Blog - Startup

set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "SITE=%ROOT%\blog"
set "PORT=4000"

echo ============================================
echo   Hexo Blog Startup
echo ============================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js is not installed or not in PATH.
  goto :fail
)

if not exist "%SITE%\_config.yml" (
  echo [ERROR] Hexo site not found: %SITE%
  goto :fail
)

if not exist "%SITE%\node_modules\hexo\bin\hexo" (
  echo [INFO] Dependencies not found. Installing with yarn...
  pushd "%SITE%"
  call yarn install --non-interactive
  popd
  if errorlevel 1 goto :fail
)

echo [INFO] Starting Hexo server on http://127.0.0.1:%PORT%/
echo [INFO] Close this window or press Ctrl+C to stop the server.
echo.

pushd "%SITE%"
start "Hexo-Server" /b node "node_modules\hexo\bin\hexo" server --port %PORT% --ip 127.0.0.1
popd

call :wait_port %PORT% 30
if errorlevel 1 (
  echo [WARN] Port %PORT% is not listening yet. Opening browser anyway...
) else (
  echo [OK] Server is listening on port %PORT%.
)

start "" "http://127.0.0.1:%PORT%/"

:hold
ping -n 60 127.0.0.1 >nul 2>nul
goto :hold

:wait_port
set "WP_PORT=%~1"
set /a WP_LEFT=%~2
:wait_port_loop
netstat -ano | findstr /r /c:":%WP_PORT% " | findstr "LISTENING" >nul 2>nul
if not errorlevel 1 exit /b 0
set /a WP_LEFT-=1
if %WP_LEFT% LEQ 0 exit /b 1
ping -n 2 127.0.0.1 >nul 2>nul
goto :wait_port_loop

:fail
echo.
echo [FAILED] Startup aborted.
pause
exit /b 1
