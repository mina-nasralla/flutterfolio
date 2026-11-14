@echo off
setlocal enabledelayedexpansion
title FlutterFolio -- Automated GitHub Pages Deployer ^& URL Injector

echo ======================================================================
echo   FlutterFolio -- 1-Click Secure GitHub Pages Deployer
echo   (Code Protection + Private Repo Isolation + Zero-Touch Auto Deploy)
echo ======================================================================
echo.

set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"

:: Determine portfolio_assets root directory (if launched from scripts\ subfolder, go up one level)
if exist "%SCRIPT_DIR%\..\portfolio" (
    for %%I in ("%SCRIPT_DIR%\..") do set "ROOT_DIR=%%~fI"
) else (
    for %%I in ("%SCRIPT_DIR%") do set "ROOT_DIR=%%~fI"
)
for %%I in ("%ROOT_DIR%\..") do set "PROJECT_ROOT=%%~fI"

set "SRC_WEB=%ROOT_DIR%\interactive_demo\web"
set "DIST_DIR=%ROOT_DIR%\dist_gh_pages"
set "SRC_SIMULATOR=%ROOT_DIR%\portfolio\presentations\live_demo.html"
set "SRC_SHOWCASE=%ROOT_DIR%\portfolio\presentations\showcase_presentation.html"
set "CFG_FILE=%ROOT_DIR%\interactive_demo\demo_config.json"
set "PUBSPEC_FILE=%PROJECT_ROOT%\pubspec.yaml"

:: Note: SRC_WEB is validated right before staging [2/5] so fast reuse of an already-live GitHub Pages site works without rebuilding.

:: Initialize in-memory PowerShell GitHub REST API Helper (zero tokens saved to disk, zero double quotes)
set "GH_REST_PS=[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $act = $env:API_ACTION; $prevIn = [Console]::InputEncoding; [Console]::InputEncoding = [System.Text.Encoding]::ASCII; $lf = [char]10; $bytes = [System.Text.Encoding]::ASCII.GetBytes('protocol=https' + $lf + 'host=github.com' + $lf + $lf); $psi = New-Object System.Diagnostics.ProcessStartInfo 'git', 'credential fill'; $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.UseShellExecute = $false; if($act -eq 'AUTH_INTERACTIVE'){ $psi.EnvironmentVariables['GCM_INTERACTIVE'] = 'always'; $psi.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '1' } else { $psi.EnvironmentVariables['GCM_INTERACTIVE'] = 'never'; $psi.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0' }; $p = [System.Diagnostics.Process]::Start($psi); $p.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length); $p.StandardInput.BaseStream.Close(); $raw = $p.StandardOutput.ReadToEnd(); $p.WaitForExit(); [Console]::InputEncoding = $prevIn; $tok = ''; foreach($l in ($raw -split '\r?\n')){ if($l -match '^password=(.+)$'){ $tok = $matches[1] } }; if(-not $tok){ Write-Output 'NO_TOKEN'; exit 0 }; $hdr = @{ Authorization = ('Bearer ' + $tok); 'User-Agent' = 'FlutterFolio'; Accept = 'application/vnd.github+json' }; $own = $env:API_OWNER; $rep = $env:API_REPO; $br = $env:API_BRANCH; $dsc = $env:API_DESC; function NormTok($s){ if(-not $s){return ''}; $s=$s.ToLower(); foreach($sf in @('-demo-public','-demo','_demo_public','_demo')){ if($s.EndsWith($sf)){ $s=$s.Substring(0,$s.Length-$sf.Length) } }; return ($s -replace '[^a-z0-9]+','') }; try { if(($act -eq 'AUTH_CHECK') -or ($act -eq 'AUTH_INTERACTIVE')){ $u = Invoke-RestMethod -Uri 'https://api.github.com/user' -Headers $hdr -Method Get; Write-Output ('OK|' + $u.login) } elseif($act -eq 'FIND_DEMO_AND_PAGES'){ $toks = @(); foreach($x in ($rep -split ',')){ $nx = NormTok $x; if($nx){ $toks += $nx } }; $repos = Invoke-RestMethod -Uri 'https://api.github.com/user/repos?per_page=100&type=owner&sort=updated' -Headers $hdr -Method Get; $hit = $null; foreach($r in $repos){ if($r.private){ continue }; $rn = $r.name; if(-not ($rn.ToLower().EndsWith('-demo') -or $rn.ToLower().EndsWith('-demo-public'))){ continue }; if($toks -contains (NormTok $rn)){ $hit = $r; break } }; if($hit){ $pstat = 'NOPAGES'; if($hit.has_pages){ $pstat = 'LIVE' } else { try { $pg = Invoke-RestMethod -Uri ('https://api.github.com/repos/' + $own + '/' + $hit.name + '/pages') -Headers $hdr -Method Get; if($pg.html_url){ $pstat = 'LIVE' } } catch {} }; Write-Output ('FOUND|' + $hit.name + '|' + $pstat + '|' + $hit.clone_url) } else { Write-Output 'NOTFOUND' } } elseif($act -eq 'CHECK_PAGES'){ try { $pg = Invoke-RestMethod -Uri ('https://api.github.com/repos/' + $own + '/' + $rep + '/pages') -Headers $hdr -Method Get; Write-Output ('LIVE|' + $pg.html_url) } catch { Write-Output 'NOPAGES' } } elseif($act -eq 'CHECK_REPO'){ try { $r = Invoke-RestMethod -Uri ('https://api.github.com/repos/' + $own + '/' + $rep) -Headers $hdr -Method Get; if($r.private){ Write-Output ('PRIVATE|' + $r.clone_url) } else { Write-Output ('PUBLIC|' + $r.clone_url) } } catch { Write-Output 'NOTFOUND' } } elseif($act -eq 'CREATE_PUBLIC_REPO'){ try { $r = Invoke-RestMethod -Uri ('https://api.github.com/repos/' + $own + '/' + $rep) -Headers $hdr -Method Get; if($r.private){ Write-Output 'IS_PRIVATE' } else { Write-Output ('EXISTS|' + $r.clone_url) } } catch { $body = (@{ name = $rep; private = $false; auto_init = $false; description = $dsc } | ConvertTo-Json -Compress); $c = Invoke-RestMethod -Uri 'https://api.github.com/user/repos' -Headers $hdr -Method Post -Body $body -ContentType 'application/json'; Write-Output ('CREATED|' + $c.clone_url) } } elseif($act -eq 'ENABLE_PAGES'){ try { $body = (@{ source = @{ branch = $br; path = '/' } } | ConvertTo-Json -Depth 3 -Compress); $pg = Invoke-RestMethod -Uri ('https://api.github.com/repos/' + $own + '/' + $rep + '/pages') -Headers $hdr -Method Post -Body $body -ContentType 'application/json'; Write-Output ('ENABLED|' + $pg.html_url) } catch { if($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 409){ Write-Output 'ALREADY_ENABLED' } else { Write-Output ('PAGES_WARN|' + $_.Exception.Message) } } } } catch { Write-Output ('API_ERR|' + $_.Exception.Message) }"

:: ----------------------------------------------------------------------
:: Read parent project remote STRICTLY read-only BEFORE initializing isolation
:: (Used ONLY to prevent deploying into a private source repository)
:: ----------------------------------------------------------------------
set "PARENT_REMOTE="
set "PARENT_USER="
set "PARENT_REPO="
if exist "%PROJECT_ROOT%\.git" (
    for /f "tokens=*" %%p in ('git --git-dir="%PROJECT_ROOT%\.git" config --get remote.origin.url 2^>nul') do set "PARENT_REMOTE=%%p"
)
if not "!PARENT_REMOTE!"=="" (
    set "PARSE_TARGET_URL=!PARENT_REMOTE!"
    for /f "tokens=1,2 delims=|" %%a in ('powershell -NoProfile -Command "$u=$env:PARSE_TARGET_URL.Trim().TrimEnd('/'); if($u.EndsWith('.git')){$u=$u.Substring(0,$u.Length-4)}; if($u -match '[:/]([^/:]+)/([^/]+)$'){ Write-Output ($matches[1]+'|'+$matches[2]) }"') do (
        set "PARENT_USER=%%a"
        set "PARENT_REPO=%%b"
    )
)

:: ----------------------------------------------------------------------
:: [0/5] MANDATORY GIT ISOLATION INSIDE dist_gh_pages\
:: Guarantees Git and gh CLI NEVER walk up to parent <PROJECT_PATH>\.git
:: ----------------------------------------------------------------------
echo [0/5] Enforcing strict Git isolation inside dist_gh_pages...
if not exist "%DIST_DIR%" mkdir "%DIST_DIR%"
cd /d "%DIST_DIR%"

if not exist "%DIST_DIR%\.git" (
    git init -b gh-pages >nul 2>&1
    if !ERRORLEVEL! NEQ 0 (
        git init >nul 2>&1
        git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" branch -M gh-pages >nul 2>&1
    )
)

set "GIT_DIR=%DIST_DIR%\.git"
set "GIT_WORK_TREE=%DIST_DIR%"

set "GIT_TOP="
for /f "tokens=*" %%t in ('git rev-parse --show-toplevel 2^>nul') do set "GIT_TOP=%%t"
set "GIT_TOP_RESOLVED="
set "DIST_DIR_RESOLVED="
for /f "tokens=*" %%p in ('powershell -NoProfile -Command "Write-Output (Get-Item -LiteralPath $env:GIT_TOP).FullName.TrimEnd('\')"') do set "GIT_TOP_RESOLVED=%%p"
for /f "tokens=*" %%d in ('powershell -NoProfile -Command "Write-Output (Get-Item -LiteralPath $env:DIST_DIR).FullName.TrimEnd('\')"') do set "DIST_DIR_RESOLVED=%%d"
if /i not "!GIT_TOP_RESOLVED!"=="!DIST_DIR_RESOLVED!" (
    echo [ERROR] Git isolation check failed. Toplevel '!GIT_TOP_RESOLVED!' does not match '!DIST_DIR_RESOLVED!'.
    echo Aborting immediately to protect parent repository.
    if not "%DEPLOY_DRY_RUN%"=="1" pause
    exit /b 1
)
echo [OK] Isolated Git root verified: !GIT_TOP_RESOLVED!
echo.

:: Check existing remote strictly from isolated dist_gh_pages\.git
set "EXISTING_REMOTE="
for /f "tokens=*" %%i in ('git --git-dir="%DIST_DIR%\.git" config --get remote.origin.url 2^>nul') do set "EXISTING_REMOTE=%%i"

:: ----------------------------------------------------------------------
:: Detect Dual-Engine GitHub Automation Mode:
:: Engine 1 = gh CLI | Engine 2 = GitHub REST API via Git Credential Manager
:: ----------------------------------------------------------------------
set "GH_API_MODE=none"
set "GH_AUTH_USER="

where gh >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    gh auth status >nul 2>&1
    if !ERRORLEVEL! EQU 0 (
        set "GH_API_MODE=cli"
        for /f "tokens=*" %%u in ('gh api user -q .login 2^>nul') do set "GH_AUTH_USER=%%u"
    )
)

if "!GH_API_MODE!"=="none" (
    set "API_ACTION=AUTH_CHECK"
    call :RUN_GH_REST
    for /f "tokens=1,2 delims=|" %%a in ("!API_OUT!") do (
        if "%%a"=="OK" (
            set "GH_API_MODE=rest"
            set "GH_AUTH_USER=%%b"
        )
    )
)

:: ----------------------------------------------------------------------
:: In-Flight Interactive GitHub Sign-In + Code Protection Reassurance Gate
:: Triggered automatically when unauthenticated so deployment finishes cleanly
:: ----------------------------------------------------------------------
if not "!GH_API_MODE!"=="none" goto SKIP_SIGNIN
if "%DEPLOY_DRY_RUN%"=="1" goto SKIP_SIGNIN
if not "%DEPLOY_REPO_URL%"=="" goto SKIP_SIGNIN

echo.
echo ======================================================================
echo   [^^!] GitHub Sign-In Required for 1-Click Auto-Deployment
echo ======================================================================
echo   * Code Protection Guarantee: ONLY the compiled Web Release build
echo     ^(0 .dart source files^) will be uploaded to a public demo repo.
echo   * Your original Dart source code stays 100%% PRIVATE and untouched!
echo ======================================================================
echo.
set "DO_SIGNIN=Y"
if not "%DEPLOY_AUTO_YES%"=="1" (
    set /p "DO_SIGNIN=Launch GitHub browser sign-in now to auto-create and publish? (Y/N, default Y): "
    if "!DO_SIGNIN!"=="" set "DO_SIGNIN=Y"
)
if /i not "!DO_SIGNIN!"=="Y" goto SKIP_SIGNIN

where gh >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    gh auth login --web -p https
    gh auth status >nul 2>&1
    if !ERRORLEVEL! EQU 0 (
        set "GH_API_MODE=cli"
        for /f "tokens=*" %%u in ('gh api user -q .login 2^>nul') do set "GH_AUTH_USER=%%u"
    )
)
if "!GH_API_MODE!"=="none" (
    echo Opening GitHub browser authentication via Git Credential Manager...
    set "API_ACTION=AUTH_INTERACTIVE"
    call :RUN_GH_REST
    for /f "tokens=1,2 delims=|" %%a in ("!API_OUT!") do (
        if "%%a"=="OK" (
            set "GH_API_MODE=rest"
            set "GH_AUTH_USER=%%b"
        )
    )
)
:SKIP_SIGNIN

:: Compute canonical default PUBLIC demo repo name & candidate lookup tokens
:: Deterministic priority: pubspec.yaml name / parent repo / demo_config.json appName
set "PUBSPEC_NAME="
if exist "%PUBSPEC_FILE%" (
    for /f "tokens=*" %%a in ('powershell -NoProfile -Command "$p = Get-Content $env:PUBSPEC_FILE -Encoding UTF8; foreach($l in $p){ if($l -match '^\s*name\s*:\s*([^\s#]+)'){ Write-Output ($matches[1].Trim([char]34).Trim([char]39)); break } }"') do set "PUBSPEC_NAME=%%a"
)
set "APP_NAME="
if exist "%CFG_FILE%" (
    for /f "tokens=*" %%a in ('powershell -NoProfile -Command "$c = Get-Content $env:CFG_FILE -Raw -Encoding UTF8 | ConvertFrom-Json; if($c.appName){ Write-Output $c.appName }"') do set "APP_NAME=%%a"
)

set "PUBSPEC_DEMO="
if not "!PUBSPEC_NAME!"=="" (
    for /f "tokens=*" %%a in ('powershell -NoProfile -Command "$n = ($env:PUBSPEC_NAME -replace '[^a-zA-Z0-9]+','-').Trim('-').ToLower(); if($n){ if($n.EndsWith('-demo')){$n}else{$n+'-demo'} }"') do set "PUBSPEC_DEMO=%%a"
)
set "PARENT_DEMO="
if not "!PARENT_REPO!"=="" (
    for /f "tokens=*" %%a in ('powershell -NoProfile -Command "$n = ($env:PARENT_REPO -replace '[^a-zA-Z0-9]+','-').Trim('-').ToLower(); if($n){ if($n.EndsWith('-demo')){$n}else{$n+'-demo'} }"') do set "PARENT_DEMO=%%a"
)
set "APP_DEMO="
if not "!APP_NAME!"=="" (
    for /f "tokens=*" %%a in ('powershell -NoProfile -Command "$n = ($env:APP_NAME -replace '[^a-zA-Z0-9]+','-').Trim('-').ToLower(); if($n){ if($n.EndsWith('-demo')){$n}else{$n+'-demo'} }"') do set "APP_DEMO=%%a"
)

set "DEFAULT_DEMO_REPO=flutterfolio-demo"
if not "!PUBSPEC_DEMO!"=="" (
    set "DEFAULT_DEMO_REPO=!PUBSPEC_DEMO!"
) else if not "!PARENT_DEMO!"=="" (
    set "DEFAULT_DEMO_REPO=!PARENT_DEMO!"
) else if not "!APP_DEMO!"=="" (
    set "DEFAULT_DEMO_REPO=!APP_DEMO!"
)

set "CANDIDATE_TOKENS=!APP_NAME!,!PARENT_REPO!,!PUBSPEC_NAME!,!DEFAULT_DEMO_REPO!"
set "EXISTING_DEMO_FOUND=0"
set "EXISTING_PAGES_LIVE=0"
set "REUSE_LIVE=0"

echo [1/5] Repository Configuration ^& Existing Demo Verification
echo ----------------------------------------------------------------------

:: Allow optional non-interactive override via DEPLOY_REPO_URL env var
if not "%DEPLOY_REPO_URL%"=="" (
    set "REPO_URL=%DEPLOY_REPO_URL%"
    goto VALIDATE_REPO_URL
)

if not "!GH_API_MODE!"=="none" (
    echo [INFO] Auto-Deploy Engine Ready: Mode=!GH_API_MODE! ^(User: !GH_AUTH_USER!^)
    call :FIND_EXISTING_DEMO
    if "!EXISTING_DEMO_FOUND!"=="1" (
        echo [FOUND] Existing PUBLIC demo repo matched on GitHub: !GH_AUTH_USER!/!DEFAULT_DEMO_REPO!
        if "!EXISTING_PAGES_LIVE!"=="1" (
            echo [LIVE] GitHub Pages is ALREADY active at: https://!GH_AUTH_USER!.github.io/!DEFAULT_DEMO_REPO!/
        )
    )
    set "USE_AUTO=Y"
    if not "%DEPLOY_AUTO_YES%"=="1" (
        set /p "USE_AUTO=Create/reuse dedicated PUBLIC GitHub demo repo automatically? (Y/N, default Y): "
        if "!USE_AUTO!"=="" set "USE_AUTO=Y"
    )
    if /i "!USE_AUTO!"=="Y" (
        set "NEW_REPO_NAME=!DEFAULT_DEMO_REPO!"
        if not "%DEPLOY_AUTO_YES%"=="1" (
            set /p "NEW_REPO_NAME=Enter PUBLIC repository name (default: !DEFAULT_DEMO_REPO!): "
            if "!NEW_REPO_NAME!"=="" set "NEW_REPO_NAME=!DEFAULT_DEMO_REPO!"
        )
        set "GH_USER=!GH_AUTH_USER!"
        set "GH_REPO=!NEW_REPO_NAME!"
        call :ENSURE_PUBLIC_DEMO_REPO
        goto CHECK_REUSE_LIVE
    )
)

if "%REPO_URL%"=="" (
    if not "!EXISTING_REMOTE!"=="" (
        echo Detected previous demo repository in dist_gh_pages: !EXISTING_REMOTE!
        set /p "REPO_URL=Press ENTER to use this demo repository, or paste a new PUBLIC repo URL: "
        if "!REPO_URL!"=="" set "REPO_URL=!EXISTING_REMOTE!"
    ) else (
        echo Enter a PUBLIC GitHub Repository URL for the demo ^(e.g. https://github.com/Username/!DEFAULT_DEMO_REPO!.git^):
        set /p "REPO_URL=Repository URL: "
    )
)

:VALIDATE_REPO_URL
if "%REPO_URL%"=="" (
    echo [ERROR] Repository URL cannot be empty!
    if not "%DEPLOY_DRY_RUN%"=="1" pause
    exit /b 1
)

:: Safe URL parsing supporting HTTPS, SSH, and repo names containing dots
set "PARSE_TARGET_URL=!REPO_URL!"
set "GH_USER="
set "GH_REPO="
for /f "tokens=1,2 delims=|" %%a in ('powershell -NoProfile -Command "$u=$env:PARSE_TARGET_URL.Trim().TrimEnd('/'); if($u.EndsWith('.git')){$u=$u.Substring(0,$u.Length-4)}; if($u -match '[:/]([^/:]+)/([^/]+)$'){ Write-Output ($matches[1]+'|'+$matches[2]) }"') do (
    set "GH_USER=%%a"
    set "GH_REPO=%%b"
)

if "!GH_USER!"=="" (
    echo [ERROR] Could not parse GitHub owner and repository name from URL: !REPO_URL!
    if not "%DEPLOY_DRY_RUN%"=="1" pause
    exit /b 1
)

:: ----------------------------------------------------------------------
:: Private Repository Guard: Never push gh-pages to a private source repo!
:: ----------------------------------------------------------------------
set "IS_PRIVATE_TARGET=0"
set "PRIV_REASON="

if "!GH_API_MODE!"=="cli" (
    set "API_IS_PRIV="
    for /f "tokens=*" %%p in ('gh repo view "!GH_USER!/!GH_REPO!" --json isPrivate -q .isPrivate 2^>nul') do set "API_IS_PRIV=%%p"
    if /i "!API_IS_PRIV!"=="true" (
        set "IS_PRIVATE_TARGET=1"
        set "PRIV_REASON=GitHub API reports !GH_USER!/!GH_REPO! is PRIVATE"
    )
) else if "!GH_API_MODE!"=="rest" (
    set "API_ACTION=CHECK_REPO"
    set "API_OWNER=!GH_USER!"
    set "API_REPO=!GH_REPO!"
    call :RUN_GH_REST
    for /f "tokens=1 delims=|" %%a in ("!API_OUT!") do (
        if "%%a"=="PRIVATE" (
            set "IS_PRIVATE_TARGET=1"
            set "PRIV_REASON=GitHub REST API reports !GH_USER!/!GH_REPO! is PRIVATE"
        )
    )
)

if not "!PARENT_REPO!"=="" (
    if /i "!GH_USER!/!GH_REPO!"=="!PARENT_USER!/!PARENT_REPO!" (
        set "IS_PRIVATE_TARGET=1"
        set "PRIV_REASON=Matches parent source repository (!PARENT_USER!/!PARENT_REPO!)"
    )
)

if "!IS_PRIVATE_TARGET!"=="1" goto HANDLE_PRIVATE_REPO
goto COMPUTE_LIVE_URLS

:HANDLE_PRIVATE_REPO
if /i "!GH_REPO:~-5!"=="-demo" (
    set "DEMO_REPO=!GH_REPO!-public"
) else (
    set "DEMO_REPO=!GH_REPO!-demo"
)
echo.
echo [^^!] Target repository is PRIVATE ^(GitHub Pages requires a PUBLIC repository on free plans^). Automatically switching target to standalone public repo: !GH_USER!/!DEMO_REPO!
if not "!PRIV_REASON!"=="" echo     Detail: !PRIV_REASON!

set "GH_REPO=!DEMO_REPO!"
set "CAN_AUTO_CREATE=1"
if "%DEPLOY_DRY_RUN%"=="1" set "CAN_AUTO_CREATE=0"
if "!GH_API_MODE!"=="none" set "CAN_AUTO_CREATE=0"
if "!CAN_AUTO_CREATE!"=="1" (
    call :ENSURE_PUBLIC_DEMO_REPO
) else (
    set "REPO_URL=https://github.com/!GH_USER!/!DEMO_REPO!.git"
)
echo [OK] Resolved Public Demo Target: !REPO_URL!

:CHECK_REUSE_LIVE
if "!EXISTING_PAGES_LIVE!"=="1" (
    if "%DEPLOY_REUSE_IF_LIVE%"=="1" (
        set "REUSE_LIVE=1"
    ) else if not "%DEPLOY_AUTO_YES%"=="1" if not "%DEPLOY_DRY_RUN%"=="1" (
        set "CHOICE_LIVE=S"
        set /p "CHOICE_LIVE=GitHub Pages is already LIVE. [S] Skip push & reuse existing site (fast) or [U] Force update in place? (S/U, default S): "
        if "!CHOICE_LIVE!"=="" set "CHOICE_LIVE=S"
        if /i "!CHOICE_LIVE!"=="S" set "REUSE_LIVE=1"
    )
)

:COMPUTE_LIVE_URLS
:: Dynamic Initial Route Resolution from demo_config.json
set "INIT_ROUTE="
if exist "%CFG_FILE%" (
    for /f "tokens=*" %%r in ('powershell -NoProfile -Command "$cfg = Get-Content $env:CFG_FILE -Raw -Encoding UTF8 | ConvertFrom-Json; if ($cfg.initialRoute) { $cfg.initialRoute } else { '' }"') do set "INIT_ROUTE=%%r"
)

set "LIVE_BASE=https://!GH_USER!.github.io/!GH_REPO!"
set "LIVE_SIMULATOR=!LIVE_BASE!/live_demo.html"
set "LIVE_SHOWCASE=!LIVE_BASE!/showcase.html"

set "LIVE_APP=!LIVE_BASE!/"
if not "!INIT_ROUTE!"=="" if not "!INIT_ROUTE!"=="/" (
    set "FIRST_CHAR=!INIT_ROUTE:~0,1!"
    if "!FIRST_CHAR!"=="#" (
        set "LIVE_APP=!LIVE_BASE!/!INIT_ROUTE!"
    ) else if "!FIRST_CHAR!"=="/" (
        set "LIVE_APP=!LIVE_BASE!/#/!INIT_ROUTE:~1!"
    ) else (
        set "LIVE_APP=!LIVE_BASE!/#/!INIT_ROUTE!"
    )
)

echo.
echo Target GitHub Pages: !LIVE_BASE!/
echo Initial Target Route: !LIVE_APP!
echo.

if "!REUSE_LIVE!"=="1" (
    echo [2/5] Reusing existing live GitHub Pages deployment ^(skipping bundle re-staging^)...
    goto INJECT_LIVE_URLS
)

:: ----------------------------------------------------------------------
:: Check and auto-sync compiled web release from build\web if interactive_demo\web is empty
:: ----------------------------------------------------------------------
if not exist "%SRC_WEB%\index.html" (
    if exist "%PROJECT_ROOT%\build\web\index.html" (
        echo [AUTO-SYNC] interactive_demo\web\ is missing index.html. Syncing from build\web...
        if not exist "%SRC_WEB%" mkdir "%SRC_WEB%"
        xcopy "%PROJECT_ROOT%\build\web\*" "%SRC_WEB%\" /E /I /Q /Y >nul
    )
)

:: Auto-build fallback if still missing and flutter is on PATH
if not exist "%SRC_WEB%\index.html" (
    where flutter >nul 2>&1
    if !ERRORLEVEL! EQU 0 (
        echo [AUTO-BUILD] Flutter Web release missing. Building production web bundle now...
        pushd "%PROJECT_ROOT%"
        call flutter build web --release --no-tree-shake-icons --base-href "/!GH_REPO!/"
        popd
        if exist "%PROJECT_ROOT%\build\web\index.html" (
            if not exist "%SRC_WEB%" mkdir "%SRC_WEB%"
            xcopy "%PROJECT_ROOT%\build\web\*" "%SRC_WEB%\" /E /I /Q /Y >nul
        )
    )
)

if not exist "%SRC_WEB%\index.html" (
    echo.
    echo ======================================================================
    echo [CRITICAL ERROR] COMPILED FLUTTER WEB RELEASE MISSING!
    echo Cannot find 'index.html' in either:
    echo   1. %SRC_WEB%\index.html
    echo   2. %PROJECT_ROOT%\build\web\index.html
    echo.
    echo Staging without the compiled Flutter Web application will cause GitHub
    echo Pages to serve a '404 File Not Found' error inside the live demo simulator!
    echo.
    echo Remediation:
    echo Run 'flutter build web --release --no-tree-shake-icons --base-href "/!GH_REPO!/"'
    echo inside your project root, then re-run this deployer.
    echo ======================================================================
    if not "%DEPLOY_DRY_RUN%"=="1" pause
    exit /b 1
)

echo [2/5] Staging distribution bundle (Web App + Simulator + Presentation)...
if not exist "%DIST_DIR%" mkdir "%DIST_DIR%"
xcopy "%SRC_WEB%\*" "%DIST_DIR%\" /E /I /Q /Y >nul
if exist "%SRC_SIMULATOR%" copy /y "%SRC_SIMULATOR%" "%DIST_DIR%\live_demo.html" >nul
if exist "%SRC_SHOWCASE%" copy /y "%SRC_SHOWCASE%" "%DIST_DIR%\showcase.html" >nul
type nul > "%DIST_DIR%\.nojekyll"

:: ----------------------------------------------------------------------
:: MANDATORY WEB RELEASE INTEGRITY ASSERTION (ANTI-404 GATE)
:: ----------------------------------------------------------------------
if not exist "%DIST_DIR%\index.html" (
    echo.
    echo ======================================================================
    echo [FATAL ERROR] Staging integrity check failed: %DIST_DIR%\index.html is missing!
    echo Aborting git commit and push to prevent a 404 deployment.
    echo ======================================================================
    if not "%DEPLOY_DRY_RUN%"=="1" pause
    exit /b 1
)

set "HAS_ENGINE_SCRIPT=0"
if exist "%DIST_DIR%\main.dart.js" set "HAS_ENGINE_SCRIPT=1"
if exist "%DIST_DIR%\flutter_bootstrap.js" set "HAS_ENGINE_SCRIPT=1"
if "!HAS_ENGINE_SCRIPT!"=="0" (
    echo.
    echo ======================================================================
    echo [FATAL ERROR] Staging integrity check failed: Neither main.dart.js nor flutter_bootstrap.js found in %DIST_DIR%!
    echo The compiled Flutter engine is missing, which will cause a 404 or white screen.
    echo ======================================================================
    if not "%DEPLOY_DRY_RUN%"=="1" pause
    exit /b 1
)
echo [OK] Web release bundle integrity verified (index.html + engine scripts + assets).

:: Verify zero .dart source files exist in dist_gh_pages
set "DART_COUNT=0"
for /f %%c in ('powershell -NoProfile -Command "@(Get-ChildItem -Path $env:DIST_DIR -Recurse -File | Where-Object Extension -eq '.dart').Count"') do set "DART_COUNT=%%c"
if "!DART_COUNT!"=="0" goto SKIP_DART_CLEANUP
echo [ERROR] Source code protection triggered: Found !DART_COUNT! .dart files inside dist_gh_pages! Removing them immediately...
powershell -NoProfile -Command "Get-ChildItem -Path $env:DIST_DIR -Recurse -File | Where-Object Extension -eq '.dart' | Remove-Item -Force"
:SKIP_DART_CLEANUP

:INJECT_LIVE_URLS
echo [3/5] Rewriting subpath base-href and injecting live GitHub Pages URLs...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$q = [char]34; $nl = [Environment]::NewLine;" ^
    "$liveBase = $env:LIVE_BASE; $liveSim = $env:LIVE_SIMULATOR; $liveApp = $env:LIVE_APP; $liveShow = $env:LIVE_SHOWCASE;" ^
    "$repoUrl = $env:REPO_URL; $ghRepoName = $env:GH_REPO; $dist = $env:DIST_DIR.Replace('\', '/'); $root = $env:ROOT_DIR.Replace('\', '/');" ^
    "$utf8NoBom = New-Object System.Text.UTF8Encoding $false;" ^
    "$distIdx = $dist + '/index.html';" ^
    "if (Test-Path $distIdx) {" ^
    "  $idxHtml = Get-Content $distIdx -Raw -Encoding UTF8;" ^
    "  $subBase = '<base href=' + $q + '/' + $ghRepoName + '/' + $q + '>';" ^
    "  if ($idxHtml -match '(?i)<base\s+href=\x22[^\x22]*\x22\s*/?>') {" ^
    "    $idxHtml = $idxHtml -replace '(?i)<base\s+href=\x22[^\x22]*\x22\s*/?>', $subBase;" ^
    "  } else {" ^
    "    $idxHtml = $idxHtml -replace '(?i)(<head[^>]*>)', ('$1' + $nl + '  ' + $subBase);" ^
    "  }" ^
    "  [IO.File]::WriteAllText($distIdx, $idxHtml, $utf8NoBom);" ^
    "}" ^
    "function Update-Files($simPath, $showPath) {" ^
    "  if (Test-Path $simPath) {" ^
    "    $c = Get-Content $simPath -Raw -Encoding UTF8;" ^
    "    $c = $c -replace 'id=\x22standaloneLink\x22\s+href=\x22[^\x22]*\x22', ('id='+$q+'standaloneLink'+$q+' href='+$q+$liveApp+$q);" ^
    "    if ($c -notmatch 'id=\x22liveBadge\x22') {" ^
    "      $badge = '<a id='+$q+'liveBadge'+$q+' class='+$q+'btn-link'+$q+' href='+$q+$liveBase+'/'+$q+' target='+$q+'_blank'+$q+' style='+$q+'background: rgba(34, 197, 94, 0.15); color: #4ade80; border: 1px solid rgba(34, 197, 94, 0.3);'+$q+'><span>● Live on GitHub</span></a>'+$nl+'      ';" ^
    "      $c = $c.Replace('<div class='+$q+'actions'+$q+'>', '<div class='+$q+'actions'+$q+'>'+$nl+'      ' + $badge);" ^
    "    } else {" ^
    "      $c = $c -replace 'id=\x22liveBadge\x22[^>]*href=\x22[^\x22]*\x22', ('id='+$q+'liveBadge'+$q+' class='+$q+'btn-link'+$q+' href='+$q+$liveBase+'/'+$q);" ^
    "    }" ^
    "    [IO.File]::WriteAllText($simPath, $c, $utf8NoBom);" ^
    "  }" ^
    "  if (Test-Path $showPath) {" ^
    "    $c = Get-Content $showPath -Raw -Encoding UTF8;" ^
    "    $c = $c -replace 'id=\x22navLiveAppLink\x22\s+href=\x22[^\x22]*\x22', ('id='+$q+'navLiveAppLink'+$q+' href='+$q+$liveApp+$q);" ^
    "    $c = $c -replace 'id=\x22btnOpenSimulator\x22\s+href=\x22[^\x22]*\x22', ('id='+$q+'btnOpenSimulator'+$q+' href='+$q+$liveSim+$q);" ^
    "    $c = $c -replace 'id=\x22btnLaunchWebApp\x22\s+href=\x22[^\x22]*\x22', ('id='+$q+'btnLaunchWebApp'+$q+' href='+$q+$liveApp+$q);" ^
    "    [IO.File]::WriteAllText($showPath, $c, $utf8NoBom);" ^
    "  }" ^
    "};" ^
    "Update-Files ($dist + '/live_demo.html') ($dist + '/showcase.html');" ^
    "Update-Files ($root + '/portfolio/presentations/live_demo.html') ($root + '/portfolio/presentations/showcase_presentation.html');" ^
    "$cfgPath = $root + '/interactive_demo/demo_config.json';" ^
    "if (Test-Path $cfgPath) {" ^
    "  $cfg = Get-Content $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json;" ^
    "  $dep = [PSCustomObject]@{ provider='GitHub Pages'; repository=$repoUrl; visibility='public'; live_base_url=$liveBase; live_simulator_url=$liveSim; standalone_app_url=$liveApp; showcase_presentation_url=$liveShow };" ^
    "  $cfg | Add-Member -NotePropertyName 'deployment' -NotePropertyValue $dep -Force;" ^
    "  $jsonStr = $cfg | ConvertTo-Json -Depth 5;" ^
    "  [IO.File]::WriteAllText($cfgPath, $jsonStr, $utf8NoBom);" ^
    "  [IO.File]::WriteAllText(($dist + '/demo_config.json'), $jsonStr, $utf8NoBom);" ^
    "}"

echo.
if "!REUSE_LIVE!"=="1" (
    echo [4/5] Skipped local Git commit ^(existing live demo reused^).
    echo [5/5] Skipped remote push ^& Pages creation ^(already live on GitHub Pages^).
    goto DEPLOY_SUMMARY
)

echo [4/5] Committing to isolated dist_gh_pages repo...
cd /d "%DIST_DIR%"
git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" config user.name "Portfolio Deployer"
git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" config user.email "deploy@portfolio.local"
git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" add -A
git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" commit -m "Deploy compiled Flutter Web release with injected live URLs" >nul 2>&1

git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" remote add origin "!REPO_URL!" >nul 2>&1
git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" remote set-url origin "!REPO_URL!" >nul 2>&1

set "BRANCH=gh-pages"
if "%DEPLOY_DRY_RUN%"=="1" (
    echo [DRY-RUN] Skipping git push and GitHub Pages API call.
    goto DEPLOY_SUMMARY
)

echo [5/5] Pushing compiled bundle to !REPO_URL!...
git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" push -u origin gh-pages --force
if %ERRORLEVEL% NEQ 0 (
    echo Pushing to branch 'main'...
    git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" branch -M main
    git --git-dir="%DIST_DIR%\.git" --work-tree="%DIST_DIR%" push -u origin main --force
    set "BRANCH=main"
)

if "!EXISTING_PAGES_LIVE!"=="1" (
    echo [OK] GitHub Pages already enabled for !GH_USER!/!GH_REPO! ^(updated content in place^).
) else if "!GH_API_MODE!"=="cli" (
    echo Enabling GitHub Pages via gh CLI on !GH_USER!/!GH_REPO! ^(branch: !BRANCH!^)...
    gh api "repos/!GH_USER!/!GH_REPO!/pages" -X POST -f "source[branch]=!BRANCH!" -f "source[path]=/" >nul 2>&1
) else if "!GH_API_MODE!"=="rest" (
    echo Enabling GitHub Pages via REST API on !GH_USER!/!GH_REPO! ^(branch: !BRANCH!^)...
    set "API_ACTION=ENABLE_PAGES"
    set "API_OWNER=!GH_USER!"
    set "API_REPO=!GH_REPO!"
    set "API_BRANCH=!BRANCH!"
    call :RUN_GH_REST
    echo     Pages Status: !API_OUT!
)

:DEPLOY_SUMMARY
echo.
echo ======================================================================
echo   DEPLOYMENT ^& URL INJECTION COMPLETED SUCCESSFULLY!
echo ======================================================================
echo.
echo   * Deployment Engine:        !GH_API_MODE!
echo   * Target Public Repository: !REPO_URL!
echo   * Isolated Git Root:        !DIST_DIR!\.git
echo   * Standalone Web App URL:   !LIVE_APP!
echo   * Multi-Device Simulator:   !LIVE_SIMULATOR!
echo   * Engineering Showcase:     !LIVE_SHOWCASE!
echo.
if not "%DEPLOY_DRY_RUN%"=="1" if not "%DEPLOY_AUTO_YES%"=="1" pause
exit /b 0

:: ----------------------------------------------------------------------
:: SUBROUTINE: Discover existing PUBLIC demo repo & live GitHub Pages
:: ----------------------------------------------------------------------
:FIND_EXISTING_DEMO
if "!GH_API_MODE!"=="cli" (
    for /f "tokens=*" %%f in ('gh api "user/repos?per_page=100&type=owner&sort=updated" 2^>nul ^| powershell -NoProfile -Command "$raw = [Console]::In.ReadToEnd(); function NormTok($s){ if(-not $s){return ''}; $s=$s.ToLower(); foreach($sf in @('-demo-public','-demo','_demo_public','_demo')){ if($s.EndsWith($sf)){ $s=$s.Substring(0,$s.Length-$sf.Length) } }; return ($s -replace '[^a-z0-9]+','') }; $toks = @(); foreach($x in ($env:CANDIDATE_TOKENS -split ',')){ $nx = NormTok $x; if($nx){ $toks += $nx } }; try { $repos = $raw | ConvertFrom-Json } catch { $repos = @() }; foreach($r in $repos){ if($r.private){ continue }; $rn = $r.name; if(-not ($rn.ToLower().EndsWith('-demo') -or $rn.ToLower().EndsWith('-demo-public'))){ continue }; if($toks -contains (NormTok $rn)){ $pstat = if($r.has_pages){'LIVE'}else{'NOPAGES'}; Write-Output ('FOUND|'+$rn+'|'+$pstat); exit 0 } }; Write-Output 'NOTFOUND'"') do (
        for /f "tokens=1,2,3 delims=|" %%a in ("%%f") do (
            if "%%a"=="FOUND" (
                set "EXISTING_DEMO_FOUND=1"
                set "DEFAULT_DEMO_REPO=%%b"
                if "%%c"=="LIVE" set "EXISTING_PAGES_LIVE=1"
            )
        )
    )
    exit /b 0
)
if "!GH_API_MODE!"=="rest" (
    set "API_ACTION=FIND_DEMO_AND_PAGES"
    set "API_OWNER=!GH_AUTH_USER!"
    set "API_REPO=!CANDIDATE_TOKENS!"
    call :RUN_GH_REST
    for /f "tokens=1,2,3 delims=|" %%a in ("!API_OUT!") do (
        if "%%a"=="FOUND" (
            set "EXISTING_DEMO_FOUND=1"
            set "DEFAULT_DEMO_REPO=%%b"
            if "%%c"=="LIVE" set "EXISTING_PAGES_LIVE=1"
        )
    )
)
exit /b 0

:: ----------------------------------------------------------------------
:: SUBROUTINE: Create or verify standalone PUBLIC demo repository
:: Supports both Engine 1 (gh CLI) and Engine 2 (GitHub REST API)
:: ----------------------------------------------------------------------
:ENSURE_PUBLIC_DEMO_REPO
set "API_DESC=Interactive Live Demo and Portfolio Showcase"
if "!GH_API_MODE!"=="cli" (
    set "CHK_PRIV="
    for /f "tokens=*" %%v in ('gh repo view "!GH_USER!/!GH_REPO!" --json isPrivate -q .isPrivate 2^>nul') do set "CHK_PRIV=%%v"
    if /i "!CHK_PRIV!"=="true" (
        if /i "!GH_REPO:~-5!"=="-demo" (set "GH_REPO=!GH_REPO!-public") else (set "GH_REPO=!GH_REPO!-demo")
        echo [^^!] Target repo '!GH_REPO!' was PRIVATE. Switched to standalone PUBLIC repo: !GH_USER!/!GH_REPO!
    )
    gh repo view "!GH_USER!/!GH_REPO!" >nul 2>&1
    if !ERRORLEVEL! EQU 0 (
        echo [OK] Using existing PUBLIC GitHub repository: https://github.com/!GH_USER!/!GH_REPO!
        for /f "tokens=*" %%p in ('gh api "repos/!GH_USER!/!GH_REPO!/pages" -q .html_url 2^>nul') do if not "%%p"=="" set "EXISTING_PAGES_LIVE=1"
    ) else (
        if not "%DEPLOY_DRY_RUN%"=="1" (
            echo Creating PUBLIC GitHub repository via gh CLI: !GH_USER!/!GH_REPO!...
            gh repo create "!GH_REPO!" --public --description "!API_DESC!" >nul 2>&1
        )
    )
    set "REPO_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
    exit /b 0
)

if "!GH_API_MODE!"=="rest" (
    if "%DEPLOY_DRY_RUN%"=="1" (
        set "API_ACTION=CHECK_REPO"
    ) else (
        set "API_ACTION=CREATE_PUBLIC_REPO"
    )
    set "API_OWNER=!GH_USER!"
    set "API_REPO=!GH_REPO!"
    call :RUN_GH_REST
    for /f "tokens=1,2 delims=|" %%a in ("!API_OUT!") do (
        if "%%a"=="IS_PRIVATE" (
            if /i "!GH_REPO:~-5!"=="-demo" (set "GH_REPO=!GH_REPO!-public") else (set "GH_REPO=!GH_REPO!-demo")
            echo [^^!] Target repo was PRIVATE. Automatically switching to standalone PUBLIC repo: !GH_USER!/!GH_REPO!
            if not "%DEPLOY_DRY_RUN%"=="1" (
                set "API_ACTION=CREATE_PUBLIC_REPO"
                set "API_REPO=!GH_REPO!"
                call :RUN_GH_REST
            )
        ) else if "%%a"=="PRIVATE" (
            if /i "!GH_REPO:~-5!"=="-demo" (set "GH_REPO=!GH_REPO!-public") else (set "GH_REPO=!GH_REPO!-demo")
            echo [^^!] Target repo was PRIVATE. Switched in dry-run to standalone PUBLIC repo: !GH_USER!/!GH_REPO!
        ) else if "%%a"=="CREATED" (
            echo [OK] Created PUBLIC GitHub repository via REST API: https://github.com/!GH_USER!/!GH_REPO!
        ) else if "%%a"=="EXISTS" (
            echo [OK] Using existing PUBLIC GitHub repository: https://github.com/!GH_USER!/!GH_REPO!
            set "API_ACTION=CHECK_PAGES"
            call :RUN_GH_REST
            for /f "tokens=1 delims=|" %%p in ("!API_OUT!") do if "%%p"=="LIVE" set "EXISTING_PAGES_LIVE=1"
        ) else if "%%a"=="PUBLIC" (
            echo [OK] Verified existing PUBLIC GitHub repository: https://github.com/!GH_USER!/!GH_REPO!
            set "API_ACTION=CHECK_PAGES"
            call :RUN_GH_REST
            for /f "tokens=1 delims=|" %%p in ("!API_OUT!") do if "%%p"=="LIVE" set "EXISTING_PAGES_LIVE=1"
        ) else if "%%a"=="NOTFOUND" (
            echo [DRY-RUN] Verified repo does not exist yet; would create PUBLIC repository: https://github.com/!GH_USER!/!GH_REPO!
        ) else (
            echo [WARN] GitHub REST API notice: !API_OUT!
        )
    )
    set "REPO_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
    exit /b 0
)
set "REPO_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
exit /b 0

:: ----------------------------------------------------------------------
:: SUBROUTINE: Execute in-memory PowerShell GitHub REST helper safely
:: ----------------------------------------------------------------------
:RUN_GH_REST
set "API_OUT=NONE"
for /f "tokens=*" %%r in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "& ([ScriptBlock]::Create($env:GH_REST_PS))"') do set "API_OUT=%%r"
exit /b 0
