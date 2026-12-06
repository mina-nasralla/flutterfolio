@echo off
title FlutterFolio -- Web Build Folder Terminal (Manual Git Push)

set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

if exist "%SCRIPT_DIR%\dist_gh_pages" (
    set "BUILD_DIR=%SCRIPT_DIR%\dist_gh_pages"
) else if exist "%SCRIPT_DIR%\..\dist_gh_pages" (
    for %%I in ("%SCRIPT_DIR%\..\dist_gh_pages") do set "BUILD_DIR=%%~fI"
) else (
    echo [ERROR] dist_gh_pages folder not found!
    pause
    exit /b 1
)

cd /d "%BUILD_DIR%"
cls
echo ======================================================================
echo   FlutterFolio -- Ready-to-Upload Web Build Folder (100%% Manual)
echo ======================================================================
echo.
echo   Full Path: %BUILD_DIR%
echo.
echo   Nothing has been committed or pushed automatically.
echo   You are now inside the exact folder ready to publish.
echo.
echo   After creating your Public repo on https://github.com/new ,
echo   you can run your own git commands right here (one by one):
echo.
echo     git init -b main
echo     git add .
echo     git commit -m "Publish Flutter Web demo"
echo     git remote add origin https://github.com/^<username^>/^<repo-name^>.git
echo     git push -u origin main
echo.
echo   Tip: Remember to update ^<base href="/^<repo-name^>/"^> in index.html
echo        if hosting at https://^<username^>.github.io/^<repo-name^>/
echo ======================================================================
echo.
cmd /k
