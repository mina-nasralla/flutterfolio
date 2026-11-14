@echo off
setlocal enabledelayedexpansion
title FlutterFolio -- Live Demo Server (Port 5055)

echo ======================================================================
echo   FlutterFolio -- Interactive Multi-Device Live Demo Launcher
echo ======================================================================
echo.

set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

:: Determine root directory (if launched from scripts or interactive_demo, go up one level)
if exist "%SCRIPT_DIR%..\portfolio" (
    cd ..
)
set "ROOT_DIR=%CD%"

set PORT=5055
set APP_URL=http://localhost:%PORT%/portfolio/presentations/live_demo.html

:: Dynamic Initial Route Resolution from demo_config.json
set "INIT_ROUTE="
set "CFG_FILE_PATH=%ROOT_DIR%\interactive_demo\demo_config.json"
if exist "%CFG_FILE_PATH%" (
    for /f "tokens=*" %%r in ('powershell -NoProfile -Command "$cfg = Get-Content $env:CFG_FILE_PATH -Raw -Encoding UTF8 | ConvertFrom-Json; if ($cfg.initialRoute) { $cfg.initialRoute } else { '' }"') do set "INIT_ROUTE=%%r"
)

if not "!INIT_ROUTE!"=="" if not "!INIT_ROUTE!"=="/" (
    set "FIRST_CHAR=!INIT_ROUTE:~0,1!"
    if "!FIRST_CHAR!"=="#" (
        set "STANDALONE_URL=http://localhost:%PORT%/interactive_demo/web/index.html!INIT_ROUTE!"
    ) else if "!FIRST_CHAR!"=="/" (
        set "STANDALONE_URL=http://localhost:%PORT%/interactive_demo/web/index.html#/!INIT_ROUTE:~1!"
    ) else (
        set "STANDALONE_URL=http://localhost:%PORT%/interactive_demo/web/index.html#/!INIT_ROUTE!"
    )
) else (
    set "STANDALONE_URL=http://localhost:%PORT%/interactive_demo/web/index.html"
)

echo [1/3] Detecting runtime environment...
where python >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set "RUNNER=python"
    goto START_SERVER
)

where py >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set "RUNNER=py"
    goto START_SERVER
)

echo [WARNING] Python was not found in PATH.
echo Attempting to start lightweight PowerShell HTTP server on port %PORT%...
start "" "%APP_URL%"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$port = %PORT%; $listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:' + $port + '/'); $listener.Start(); Write-Host 'PowerShell HTTP Server listening on port ' $port; while ($listener.IsListening) { $context = $listener.GetContext(); $req = $context.Request; $res = $context.Response; $localPath = '.' + $req.Url.LocalPath.Replace('/', [IO.Path]::DirectorySeparatorChar); if ([IO.Directory]::Exists($localPath)) { $localPath = [IO.Path]::Combine($localPath, 'index.html'); } if ([IO.File]::Exists($localPath)) { $bytes = [IO.File]::ReadAllBytes($localPath); $res.ContentLength64 = $bytes.Length; $res.OutputStream.Write($bytes, 0, $bytes.Length); } else { $res.StatusCode = 404; } $res.OutputStream.Close(); }"
goto DONE

:START_SERVER
echo [2/3] Initializing local HTTP server on port %PORT%...

:: Launch browser after 1.5 seconds delay so server socket is guaranteed ready
start /min cmd /c "timeout /t 1 /nobreak >nul & start %APP_URL%"

echo [3/3] Server is LIVE!
echo.
echo ======================================================================
echo   * Multi-Device Live Simulator: %APP_URL%
echo   * Standalone Web App:         %STANDALONE_URL%
echo ======================================================================
echo.
echo [INFO] Keep this window open while testing the application.
echo [INFO] Press Ctrl+C in this window when you wish to stop the server.
echo.

%RUNNER% -m http.server %PORT%

:DONE
pause
