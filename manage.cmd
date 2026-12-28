@echo off
setlocal
chcp 65001 >nul
title Hexo Blog - Build and Deploy

set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "SITE=%ROOT%\blog"
set "HEXO=%SITE%\node_modules\hexo\bin\hexo"

echo ============================================
echo   Hexo Blog Build and Deploy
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

if not exist "%HEXO%" (
  echo [INFO] Dependencies not found. Installing with yarn...
  pushd "%SITE%"
  call yarn install --non-interactive
  popd
  if errorlevel 1 goto :fail
)

pushd "%SITE%"

echo [1/3] Cleaning generated files...
node "%HEXO%" clean
if errorlevel 1 goto :fail

echo [2/3] Generating static site...
node "%HEXO%" generate
if errorlevel 1 goto :fail

echo [3/3] Deploying to gh-pages branch...
node "%HEXO%" deploy
if errorlevel 1 goto :fail

popd

echo.
echo [OK] Build and deploy completed.
echo      Target branch: gh-pages
echo      Site URL: https://deepinsea.github.io/
goto :end

:fail
popd
echo.
echo [FAILED] Build or deploy failed. See messages above.
pause
exit /b 1

:end
echo.
pause
exit /b 0
