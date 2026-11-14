#!/usr/bin/env bash
# FlutterFolio -- Automated GitHub Pages Deployer & URL Injector (Unix/macOS)
# Features: Strict Git Isolation, Private Repo Guard, Dual-Engine Auto Public Repo Creation (gh CLI + REST API)
set -e

echo "======================================================================"
echo "  FlutterFolio -- 1-Click Secure GitHub Pages Deployer"
echo "  (Code Protection + Private Repo Isolation + Zero-Touch Auto Deploy)"
echo "======================================================================"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$SCRIPT_DIR" || exit 1

# If launched from scripts/ subfolder, go up to portfolio_assets root
if [ -d "../portfolio" ]; then
    ROOT_DIR="$( cd .. && pwd )"
else
    ROOT_DIR="$SCRIPT_DIR"
fi
PROJECT_ROOT="$( cd "$ROOT_DIR/.." && pwd )"

SRC_WEB="$ROOT_DIR/interactive_demo/web"
DIST_DIR="$ROOT_DIR/dist_gh_pages"
SRC_SIMULATOR="$ROOT_DIR/portfolio/presentations/live_demo.html"
SRC_SHOWCASE="$ROOT_DIR/portfolio/presentations/showcase_presentation.html"
CFG_FILE="$ROOT_DIR/interactive_demo/demo_config.json"
PUBSPEC_FILE="$PROJECT_ROOT/pubspec.yaml"

# Note: SRC_WEB validation is checked right before staging [2/5] so fast reuse of an already-live GitHub Pages site works without rebuilding.

# Detect real working Python binary (avoiding Windows Store python3 stub)
PY_CMD=""
if command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then
    PY_CMD="python3"
elif command -v python >/dev/null 2>&1 && python --version >/dev/null 2>&1; then
    PY_CMD="python"
fi

# Helper: Run GitHub REST API action via in-memory token from 'git credential fill'
run_gh_rest() {
    local action="$1"
    local owner="${2:-}"
    local repo="${3:-}"
    local branch="${4:-gh-pages}"
    local desc="${5:-Interactive Live Demo and Portfolio Showcase}"
    if [ -z "$PY_CMD" ]; then
        echo "NO_PYTHON"
        return 0
    fi
    "$PY_CMD" -c "
import os, sys, json, re, subprocess, urllib.request, urllib.error

action, owner, repo, branch, desc = sys.argv[1:6]
env = os.environ.copy()
if action == 'AUTH_INTERACTIVE':
    env['GCM_INTERACTIVE'] = 'always'
    env['GIT_TERMINAL_PROMPT'] = '1'
else:
    env['GCM_INTERACTIVE'] = 'never'
    env['GIT_TERMINAL_PROMPT'] = '0'
res = subprocess.run(['git', 'credential', 'fill'], input='protocol=https\nhost=github.com\n\n', text=True, capture_output=True, env=env)
lines = dict(l.split('=', 1) for l in res.stdout.strip().splitlines() if '=' in l)
tok = lines.get('password', '')
if not tok:
    print('NO_TOKEN')
    sys.exit(0)

headers = {
    'Authorization': f'Bearer {tok}',
    'User-Agent': 'FlutterFolio',
    'Accept': 'application/vnd.github+json'
}

def api(url, method='GET', body=None):
    data = json.dumps(body).encode('utf-8') if body is not None else None
    h = dict(headers)
    if data is not None:
        h['Content-Type'] = 'application/json'
    req = urllib.request.Request(url, data=data, headers=h, method=method)
    with urllib.request.urlopen(req) as resp:
        return resp.status, json.loads(resp.read().decode('utf-8') or '{}')

def norm_tok(s):
    s = (s or '').lower()
    for suf in ('-demo-public', '-demo', '_demo_public', '_demo'):
        if s.endswith(suf):
            s = s[:-len(suf)]
    return re.sub(r'[^a-z0-9]+', '', s)

def check_pages(own, rep):
    try:
        st, pg = api(f'https://api.github.com/repos/{own}/{rep}/pages')
        return 'LIVE|' + pg.get('html_url', f'https://{own}.github.io/{rep}/')
    except urllib.error.HTTPError:
        return 'NOPAGES'

try:
    if action == 'AUTH_CHECK' or action == 'AUTH_INTERACTIVE':
        st, d = api('https://api.github.com/user')
        print('OK|' + d.get('login', ''))
    elif action == 'FIND_DEMO_AND_PAGES':
        tokens = {norm_tok(x) for x in repo.split(',') if norm_tok(x)}
        st, repos = api('https://api.github.com/user/repos?per_page=100&type=owner&sort=updated')
        matched = None
        for r in repos:
            if r.get('private'):
                continue
            rname = r.get('name', '')
            if not (rname.lower().endswith('-demo') or rname.lower().endswith('-demo-public')):
                continue
            if norm_tok(rname) in tokens:
                matched = r
                break
        if matched:
            pstat = 'LIVE' if matched.get('has_pages') or check_pages(owner, matched['name']).startswith('LIVE|') else 'NOPAGES'
            print(f\"FOUND|{matched['name']}|{pstat}|{matched.get('clone_url', '')}\")
        else:
            print('NOTFOUND')
    elif action == 'CHECK_PAGES':
        print(check_pages(owner, repo))
    elif action == 'CHECK_REPO':
        try:
            st, d = api(f'https://api.github.com/repos/{owner}/{repo}')
            print(('PRIVATE|' if d.get('private') else 'PUBLIC|') + d.get('clone_url', ''))
        except urllib.error.HTTPError as e:
            print('NOTFOUND' if e.code == 404 else f'API_ERR|{e.code}')
    elif action == 'CREATE_PUBLIC_REPO':
        try:
            st, d = api(f'https://api.github.com/repos/{owner}/{repo}')
            print('IS_PRIVATE' if d.get('private') else 'EXISTS|' + d.get('clone_url', ''))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                st, c = api('https://api.github.com/user/repos', method='POST', body={
                    'name': repo, 'private': False, 'auto_init': False, 'description': desc
                })
                print('CREATED|' + c.get('clone_url', ''))
            else:
                print(f'API_ERR|{e.code}')
    elif action == 'ENABLE_PAGES':
        try:
            st, pg = api(f'https://api.github.com/repos/{owner}/{repo}/pages', method='POST', body={
                'source': {'branch': branch, 'path': '/'}
            })
            print('ENABLED|' + pg.get('html_url', ''))
        except urllib.error.HTTPError as e:
            print('ALREADY_ENABLED' if e.code == 409 else f'PAGES_WARN|{e.code}')
except Exception as ex:
    print(f'API_ERR|{ex}')
" "$action" "$owner" "$repo" "$branch" "$desc" 2>/dev/null || echo "API_ERR"
}

# Read parent project remote strictly read-only before initializing isolation
PARENT_REMOTE=""
PARENT_USER=""
PARENT_REPO=""
if [ -d "$PROJECT_ROOT/.git" ]; then
    PARENT_REMOTE=$(git --git-dir="$PROJECT_ROOT/.git" config --get remote.origin.url 2>/dev/null || echo "")
fi
if [ -n "$PARENT_REMOTE" ]; then
    PARENT_CLEAN=$(echo "$PARENT_REMOTE" | sed -E 's/\.git$//')
    PARENT_USER=$(echo "$PARENT_CLEAN" | sed -E 's/.*[:\/]([^\/:]+)\/([^\/]+)$/\1/')
    PARENT_REPO=$(echo "$PARENT_CLEAN" | sed -E 's/.*[:\/]([^\/:]+)\/([^\/]+)$/\2/')
fi

# ----------------------------------------------------------------------
# [0/5] MANDATORY GIT ISOLATION INSIDE dist_gh_pages/
# Guarantees Git and gh CLI NEVER walk up to parent <PROJECT_PATH>/.git
# ----------------------------------------------------------------------
echo "[0/5] Enforcing strict Git isolation inside dist_gh_pages..."
mkdir -p "$DIST_DIR"
cd "$DIST_DIR" || exit 1

if [ ! -d "$DIST_DIR/.git" ]; then
    git init -b gh-pages >/dev/null 2>&1 || ( git init >/dev/null 2>&1 && git branch -M gh-pages >/dev/null 2>&1 )
fi

export GIT_DIR="$DIST_DIR/.git"
export GIT_WORK_TREE="$DIST_DIR"

GIT_TOP=$(git rev-parse --show-toplevel 2>/dev/null || echo "")
GIT_TOP_CANONICAL=$(cd "$GIT_TOP" 2>/dev/null && pwd -P || echo "$GIT_TOP")
DIST_CANONICAL=$(cd "$DIST_DIR" 2>/dev/null && pwd -P || echo "$DIST_DIR")
if [ "$GIT_TOP_CANONICAL" != "$DIST_CANONICAL" ]; then
    echo "[ERROR] Git isolation check failed! Toplevel '$GIT_TOP_CANONICAL' != '$DIST_CANONICAL'."
    echo "Aborting immediately to protect parent repository."
    exit 1
fi
echo "[OK] Isolated Git root verified: $GIT_TOP_CANONICAL"
echo ""

# Check existing remote strictly from isolated dist_gh_pages/.git
EXISTING_REMOTE=$(git --git-dir="$DIST_DIR/.git" config --get remote.origin.url 2>/dev/null || echo "")

# ----------------------------------------------------------------------
# Detect Dual-Engine GitHub Automation Mode:
# Engine 1 = gh CLI | Engine 2 = GitHub REST API via Git Credential Manager
# ----------------------------------------------------------------------
GH_API_MODE="none"
GH_AUTH_USER=""

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    GH_API_MODE="cli"
    GH_AUTH_USER=$(gh api user -q .login 2>/dev/null || echo "")
fi

if [ "$GH_API_MODE" = "none" ]; then
    AUTH_RES=$(run_gh_rest "AUTH_CHECK")
    if [[ "$AUTH_RES" == OK\|* ]]; then
        GH_API_MODE="rest"
        GH_AUTH_USER="${AUTH_RES#OK|}"
    fi
fi

# In-Flight Interactive GitHub Sign-In + Code Protection Reassurance Gate
if [ "$GH_API_MODE" = "none" ] && [ "${DEPLOY_DRY_RUN:-0}" != "1" ] && [ -z "${DEPLOY_REPO_URL:-}" ]; then
    echo ""
    echo "======================================================================"
    echo "  [!] GitHub Sign-In Required for 1-Click Auto-Deployment"
    echo "======================================================================"
    echo "  * Code Protection Guarantee: ONLY the compiled Web Release build"
    echo "    (0 .dart source files) will be uploaded to a public demo repo."
    echo "  * Your original Dart source code stays 100% PRIVATE and safe!"
    echo "======================================================================"
    echo ""
    DO_SIGNIN="Y"
    if [ "${DEPLOY_AUTO_YES:-0}" != "1" ]; then
        read -p "Launch GitHub browser sign-in now to auto-create and publish? (Y/N, default Y): " DO_SIGNIN
        DO_SIGNIN=${DO_SIGNIN:-Y}
    fi
    if [[ "$DO_SIGNIN" =~ ^[Yy]$ ]]; then
        if command -v gh >/dev/null 2>&1; then
            gh auth login --web -p https || true
            if gh auth status >/dev/null 2>&1; then
                GH_API_MODE="cli"
                GH_AUTH_USER=$(gh api user -q .login 2>/dev/null || echo "")
            fi
        fi
        if [ "$GH_API_MODE" = "none" ]; then
            echo "Opening GitHub browser authentication via Git Credential Manager..."
            AUTH_RES=$(run_gh_rest "AUTH_INTERACTIVE")
            if [[ "$AUTH_RES" == OK\|* ]]; then
                GH_API_MODE="rest"
                GH_AUTH_USER="${AUTH_RES#OK|}"
            fi
        fi
    fi
fi

# Compute canonical default PUBLIC demo repo name & candidate lookup tokens
# Deterministic priority: pubspec.yaml name / parent repo / demo_config.json appName
PUBSPEC_NAME=""
if [ -f "$PUBSPEC_FILE" ]; then
    PUBSPEC_NAME=$(grep -E '^[[:space:]]*name[[:space:]]*:' "$PUBSPEC_FILE" 2>/dev/null | head -n 1 | sed -E 's/^[[:space:]]*name[[:space:]]*:[[:space:]]*//; s/["'\''[:space:]#].*$//' || echo "")
fi
APP_NAME=""
if [ -f "$CFG_FILE" ] && [ -n "$PY_CMD" ]; then
    APP_NAME=$("$PY_CMD" -c "import json, sys; d=json.load(open(sys.argv[1], encoding='utf-8-sig')); print(d.get('appName', ''))" "$CFG_FILE" 2>/dev/null || echo "")
fi

to_demo_slug() {
    local clean
    clean=$(echo "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g' | sed -E 's/^-+|-+$//g')
    if [ -z "$clean" ]; then echo ""; return; fi
    if [[ "$clean" == *-demo ]]; then echo "$clean"; else echo "${clean}-demo"; fi
}

PUBSPEC_DEMO=$(to_demo_slug "$PUBSPEC_NAME")
PARENT_DEMO=$(to_demo_slug "$PARENT_REPO")
APP_DEMO=$(to_demo_slug "$APP_NAME")

DEFAULT_DEMO_REPO="flutterfolio-demo"
if [ -n "$PUBSPEC_DEMO" ]; then
    DEFAULT_DEMO_REPO="$PUBSPEC_DEMO"
elif [ -n "$PARENT_DEMO" ]; then
    DEFAULT_DEMO_REPO="$PARENT_DEMO"
elif [ -n "$APP_DEMO" ]; then
    DEFAULT_DEMO_REPO="$APP_DEMO"
fi

CANDIDATE_TOKENS="${APP_NAME},${PARENT_REPO},${PUBSPEC_NAME},${DEFAULT_DEMO_REPO}"
EXISTING_DEMO_FOUND=0
EXISTING_PAGES_LIVE=0
REUSE_LIVE=0

find_existing_demo_repo() {
    if [ "$GH_API_MODE" = "cli" ] && [ -n "$PY_CMD" ]; then
        local cli_json
        cli_json=$(gh api "user/repos?per_page=100&type=owner&sort=updated" 2>/dev/null || echo "[]")
        local found_res
        found_res=$("$PY_CMD" -c "
import sys, json, re
def norm(s):
    s = (s or '').lower()
    for suf in ('-demo-public', '-demo', '_demo_public', '_demo'):
        if s.endswith(suf): s = s[:-len(suf)]
    return re.sub(r'[^a-z0-9]+', '', s)
tokens = {norm(x) for x in sys.argv[1].split(',') if norm(x)}
try:
    repos = json.loads(sys.stdin.read() or '[]')
except Exception:
    repos = []
for r in repos:
    if r.get('private'): continue
    nm = r.get('name', '')
    if not (nm.lower().endswith('-demo') or nm.lower().endswith('-demo-public')): continue
    if norm(nm) in tokens:
        print(f'FOUND|{nm}|' + ('LIVE' if r.get('has_pages') else 'NOPAGES'))
        sys.exit(0)
print('NOTFOUND')
" "$CANDIDATE_TOKENS" <<< "$cli_json" 2>/dev/null || echo "NOTFOUND")
        if [[ "$found_res" == FOUND\|* ]]; then
            IFS='|' read -r _ f_repo f_pages <<< "$found_res"
            EXISTING_DEMO_FOUND=1
            DEFAULT_DEMO_REPO="$f_repo"
            if [ "$f_pages" = "LIVE" ]; then EXISTING_PAGES_LIVE=1; fi
        fi
    elif [ "$GH_API_MODE" = "rest" ]; then
        local found_res
        found_res=$(run_gh_rest "FIND_DEMO_AND_PAGES" "$GH_AUTH_USER" "$CANDIDATE_TOKENS")
        if [[ "$found_res" == FOUND\|* ]]; then
            IFS='|' read -r _ f_repo f_pages _ <<< "$found_res"
            EXISTING_DEMO_FOUND=1
            DEFAULT_DEMO_REPO="$f_repo"
            if [ "$f_pages" = "LIVE" ]; then EXISTING_PAGES_LIVE=1; fi
        fi
    fi
}

ensure_public_demo_repo() {
    local desc="Interactive Live Demo and Portfolio Showcase"
    if [ "$GH_API_MODE" = "cli" ]; then
        local chk_priv
        chk_priv=$(gh repo view "$GH_USER/$GH_REPO" --json isPrivate -q .isPrivate 2>/dev/null || echo "")
        if [ "$chk_priv" = "true" ]; then
            if [[ "$GH_REPO" == *-demo ]]; then GH_REPO="${GH_REPO}-public"; else GH_REPO="${GH_REPO}-demo"; fi
            echo "[!] Target repository is PRIVATE. Switching to standalone PUBLIC repo: $GH_USER/$GH_REPO"
        fi
        if gh repo view "$GH_USER/$GH_REPO" >/dev/null 2>&1; then
            echo "[OK] Using existing PUBLIC GitHub repository: https://github.com/$GH_USER/$GH_REPO"
            local pg_chk
            pg_chk=$(gh api "repos/$GH_USER/$GH_REPO/pages" -q .html_url 2>/dev/null || echo "")
            if [ -n "$pg_chk" ]; then EXISTING_PAGES_LIVE=1; fi
        else
            if [ "${DEPLOY_DRY_RUN:-0}" != "1" ]; then
                echo "Creating PUBLIC GitHub repository via gh CLI: $GH_USER/$GH_REPO..."
                gh repo create "$GH_REPO" --public --description "$desc" >/dev/null 2>&1 || true
            fi
        fi
        REPO_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
    elif [ "$GH_API_MODE" = "rest" ]; then
        local res
        local act="CREATE_PUBLIC_REPO"
        if [ "${DEPLOY_DRY_RUN:-0}" = "1" ]; then act="CHECK_REPO"; fi
        res=$(run_gh_rest "$act" "$GH_USER" "$GH_REPO" "gh-pages" "$desc")
        if [ "$res" = "IS_PRIVATE" ] || [[ "$res" == PRIVATE\|* ]]; then
            if [[ "$GH_REPO" == *-demo ]]; then GH_REPO="${GH_REPO}-public"; else GH_REPO="${GH_REPO}-demo"; fi
            echo "[!] Target repository is PRIVATE. Switching to standalone PUBLIC repo: $GH_USER/$GH_REPO"
            if [ "${DEPLOY_DRY_RUN:-0}" != "1" ]; then
                res=$(run_gh_rest "CREATE_PUBLIC_REPO" "$GH_USER" "$GH_REPO" "gh-pages" "$desc")
            fi
        fi
        if [[ "$res" == CREATED\|* ]]; then
            echo "[OK] Created PUBLIC GitHub repository via REST API: https://github.com/$GH_USER/$GH_REPO"
        elif [[ "$res" == EXISTS\|* ]] || [[ "$res" == PUBLIC\|* ]]; then
            echo "[OK] Using existing PUBLIC GitHub repository: https://github.com/$GH_USER/$GH_REPO"
            local pg_res
            pg_res=$(run_gh_rest "CHECK_PAGES" "$GH_USER" "$GH_REPO")
            if [[ "$pg_res" == LIVE\|* ]]; then EXISTING_PAGES_LIVE=1; fi
        elif [ "$res" = "NOTFOUND" ]; then
            echo "[DRY-RUN] Would create PUBLIC GitHub repository via REST API: https://github.com/$GH_USER/$GH_REPO"
        else
            echo "[WARN] GitHub REST API notice: $res"
        fi
        REPO_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
    fi
}

echo "[1/5] Repository Configuration & Existing Demo Verification"
echo "----------------------------------------------------------------------"

REPO_URL="${DEPLOY_REPO_URL:-}"
SKIP_GUARD=0

if [ -z "$REPO_URL" ] && [ "$GH_API_MODE" != "none" ]; then
    echo "[INFO] Auto-Deploy Engine Ready: Mode=$GH_API_MODE (User: $GH_AUTH_USER)"
    find_existing_demo_repo
    if [ "$EXISTING_DEMO_FOUND" -eq 1 ]; then
        echo "[FOUND] Existing PUBLIC demo repo matched on GitHub: $GH_AUTH_USER/$DEFAULT_DEMO_REPO"
        if [ "$EXISTING_PAGES_LIVE" -eq 1 ]; then
            echo "[LIVE] GitHub Pages is ALREADY active at: https://${GH_AUTH_USER}.github.io/${DEFAULT_DEMO_REPO}/"
        fi
    fi
    USE_AUTO="Y"
    if [ "${DEPLOY_AUTO_YES:-0}" != "1" ]; then
        read -p "Create/reuse dedicated PUBLIC GitHub demo repo automatically? (Y/N, default Y): " USE_AUTO
        USE_AUTO=${USE_AUTO:-Y}
    fi
    if [[ "$USE_AUTO" =~ ^[Yy]$ ]]; then
        NEW_REPO_NAME="$DEFAULT_DEMO_REPO"
        if [ "${DEPLOY_AUTO_YES:-0}" != "1" ]; then
            read -p "Enter PUBLIC repository name (default: $DEFAULT_DEMO_REPO): " NEW_REPO_NAME
            NEW_REPO_NAME=${NEW_REPO_NAME:-$DEFAULT_DEMO_REPO}
        fi
        GH_USER="$GH_AUTH_USER"
        GH_REPO="$NEW_REPO_NAME"
        ensure_public_demo_repo
        SKIP_GUARD=1
    fi
fi

if [ "$EXISTING_PAGES_LIVE" -eq 1 ] && [ "${DEPLOY_REUSE_IF_LIVE:-0}" = "1" ]; then
    REUSE_LIVE=1
elif [ "$EXISTING_PAGES_LIVE" -eq 1 ] && [ "${DEPLOY_AUTO_YES:-0}" != "1" ] && [ "${DEPLOY_DRY_RUN:-0}" != "1" ]; then
    read -p "GitHub Pages is already LIVE. [S] Skip push & reuse existing site (fast) or [U] Force update in place? (S/U, default S): " CHOICE_LIVE
    CHOICE_LIVE=${CHOICE_LIVE:-S}
    if [[ "$CHOICE_LIVE" =~ ^[Ss]$ ]]; then REUSE_LIVE=1; fi
fi

if [ "$SKIP_GUARD" -eq 0 ]; then
    if [ -z "$REPO_URL" ]; then
        if [ -n "$EXISTING_REMOTE" ]; then
            echo "Detected previous demo repository in dist_gh_pages: $EXISTING_REMOTE"
            read -p "Press ENTER to use this demo repository, or paste a new PUBLIC repo URL: " REPO_URL
            REPO_URL=${REPO_URL:-$EXISTING_REMOTE}
        else
            read -p "Enter a PUBLIC GitHub Repository URL for the demo (e.g. https://github.com/Username/$DEFAULT_DEMO_REPO.git): " REPO_URL
        fi
    fi

    if [ -z "$REPO_URL" ]; then
        echo "[ERROR] Repository URL is required!"
        exit 1
    fi

    # Parse owner and repo name safely
    CLEAN_URL=$(echo "$REPO_URL" | sed -E 's/\.git$//')
    GH_USER=$(echo "$CLEAN_URL" | sed -E 's/.*[:\/]([^\/:]+)\/([^\/]+)$/\1/')
    GH_REPO=$(echo "$CLEAN_URL" | sed -E 's/.*[:\/]([^\/:]+)\/([^\/]+)$/\2/')

    if [ -z "$GH_USER" ] || [ -z "$GH_REPO" ]; then
        echo "[ERROR] Could not parse GitHub owner and repository name from URL: $REPO_URL"
        exit 1
    fi

    # Private Repository Guard: Never push gh-pages to a private source repo!
    IS_PRIVATE_TARGET=0
    PRIV_REASON=""

    if [ "$GH_API_MODE" = "cli" ]; then
        API_IS_PRIV=$(gh repo view "$GH_USER/$GH_REPO" --json isPrivate -q .isPrivate 2>/dev/null || echo "")
        if [ "$API_IS_PRIV" = "true" ]; then
            IS_PRIVATE_TARGET=1
            PRIV_REASON="GitHub API reports $GH_USER/$GH_REPO is PRIVATE"
        fi
    elif [ "$GH_API_MODE" = "rest" ]; then
        CHK_RES=$(run_gh_rest "CHECK_REPO" "$GH_USER" "$GH_REPO")
        if [[ "$CHK_RES" == PRIVATE\|* ]]; then
            IS_PRIVATE_TARGET=1
            PRIV_REASON="GitHub REST API reports $GH_USER/$GH_REPO is PRIVATE"
        fi
    fi

    if [ -n "$PARENT_REPO" ] && [ "$GH_USER/$GH_REPO" = "$PARENT_USER/$PARENT_REPO" ]; then
        IS_PRIVATE_TARGET=1
        PRIV_REASON="Matches parent source repository ($PARENT_USER/$PARENT_REPO)"
    fi

    if [ "$IS_PRIVATE_TARGET" -eq 1 ]; then
        if [[ "$GH_REPO" == *-demo ]]; then DEMO_REPO="${GH_REPO}-public"; else DEMO_REPO="${GH_REPO}-demo"; fi
        echo ""
        echo "[!] Target repository is PRIVATE (GitHub Pages requires a PUBLIC repository on free plans). Automatically switching target to standalone public repo: $GH_USER/$DEMO_REPO"
        if [ -n "$PRIV_REASON" ]; then echo "    Detail: $PRIV_REASON"; fi

        GH_REPO="$DEMO_REPO"
        if [ "${DEPLOY_DRY_RUN:-0}" != "1" ] && [ "$GH_API_MODE" != "none" ]; then
            ensure_public_demo_repo
        else
            REPO_URL="https://github.com/${GH_USER}/${DEMO_REPO}.git"
        fi
        echo "[OK] Resolved Public Demo Target: $REPO_URL"
    fi
fi

# Dynamic Initial Route Resolution from demo_config.json
INIT_ROUTE=""
if [ -f "$CFG_FILE" ] && [ -n "$PY_CMD" ]; then
    INIT_ROUTE=$("$PY_CMD" -c "import json, sys; d=json.load(open(sys.argv[1], encoding='utf-8-sig')); print(d.get('initialRoute', ''))" "$CFG_FILE" 2>/dev/null || echo "")
fi

LIVE_BASE="https://${GH_USER}.github.io/${GH_REPO}"
LIVE_SIMULATOR="${LIVE_BASE}/live_demo.html"
LIVE_SHOWCASE="${LIVE_BASE}/showcase.html"

if [ -n "$INIT_ROUTE" ] && [ "$INIT_ROUTE" != "/" ]; then
    if [[ "$INIT_ROUTE" == \#* ]]; then
        LIVE_APP="${LIVE_BASE}/${INIT_ROUTE}"
    elif [[ "$INIT_ROUTE" == /* ]]; then
        LIVE_APP="${LIVE_BASE}/#/${INIT_ROUTE:1}"
    else
        LIVE_APP="${LIVE_BASE}/#/${INIT_ROUTE}"
    fi
else
    LIVE_APP="${LIVE_BASE}/"
fi

echo ""
echo "Target GitHub Pages: $LIVE_BASE/"
echo "Initial Target Route: $LIVE_APP"
echo ""

if [ "$REUSE_LIVE" -eq 1 ]; then
    echo "[2/5] Reusing existing live GitHub Pages deployment (skipping bundle re-staging)..."
else
        # ----------------------------------------------------------------------
    # Check and auto-sync compiled web release from build/web if interactive_demo/web is empty
    # ----------------------------------------------------------------------
    if [ ! -f "$SRC_WEB/index.html" ]; then
        if [ -f "$PROJECT_ROOT/build/web/index.html" ]; then
            echo "[AUTO-SYNC] interactive_demo/web/ is missing index.html. Syncing from build/web..."
            mkdir -p "$SRC_WEB"
            cp -R "$PROJECT_ROOT/build/web"/* "$SRC_WEB"/
        fi
    fi

    # Auto-build fallback if still missing and flutter is on PATH
    if [ ! -f "$SRC_WEB/index.html" ]; then
        if command -v flutter >/dev/null 2>&1; then
            echo "[AUTO-BUILD] Flutter Web release missing. Building production web bundle now..."
            (cd "$PROJECT_ROOT" && flutter build web --release --no-tree-shake-icons --base-href "/$GH_REPO/")
            if [ -f "$PROJECT_ROOT/build/web/index.html" ]; then
                mkdir -p "$SRC_WEB"
                cp -R "$PROJECT_ROOT/build/web"/* "$SRC_WEB"/
            fi
        fi
    fi

    if [ ! -f "$SRC_WEB/index.html" ]; then
        echo ""
        echo "======================================================================"
        echo "[CRITICAL ERROR] COMPILED FLUTTER WEB RELEASE MISSING!"
        echo "Cannot find 'index.html' in either:"
        echo "  1. $SRC_WEB/index.html"
        echo "  2. $PROJECT_ROOT/build/web/index.html"
        echo ""
        echo "Staging without the compiled Flutter Web application will cause GitHub"
        echo "Pages to serve a '404 File Not Found' error inside the live demo simulator!"
        echo ""
        echo "Remediation:"
        echo "Run 'flutter build web --release --no-tree-shake-icons --base-href "/$GH_REPO/"'"
        echo "inside your project root, then re-run this deployer."
        echo "======================================================================"
        exit 1
    fi

    echo "[2/5] Staging distribution bundle (Web App + Simulator + Presentation)..."
    mkdir -p "$DIST_DIR"
    cp -R "$SRC_WEB"/* "$DIST_DIR"/
    if [ -f "$SRC_SIMULATOR" ]; then cp "$SRC_SIMULATOR" "$DIST_DIR/live_demo.html"; fi
    if [ -f "$SRC_SHOWCASE" ]; then cp "$SRC_SHOWCASE" "$DIST_DIR/showcase.html"; fi
    touch "$DIST_DIR/.nojekyll"

    # ----------------------------------------------------------------------
    # MANDATORY WEB RELEASE INTEGRITY ASSERTION (ANTI-404 GATE)
    # ----------------------------------------------------------------------
    if [ ! -f "$DIST_DIR/index.html" ]; then
        echo ""
        echo "======================================================================"
        echo "[FATAL ERROR] Staging integrity check failed: $DIST_DIR/index.html is missing!"
        echo "Aborting git commit and push to prevent a 404 deployment."
        echo "======================================================================"
        exit 1
    fi

    if [ ! -f "$DIST_DIR/main.dart.js" ] && [ ! -f "$DIST_DIR/flutter_bootstrap.js" ]; then
        echo ""
        echo "======================================================================"
        echo "[FATAL ERROR] Staging integrity check failed: Neither main.dart.js nor flutter_bootstrap.js found in $DIST_DIR!"
        echo "The compiled Flutter engine is missing, which will cause a 404 or white screen."
        echo "======================================================================"
        exit 1
    fi
    echo "[OK] Web release bundle integrity verified (index.html + engine scripts + assets)."


    # Verify zero .dart source files exist in dist_gh_pages
    DART_COUNT=$(find "$DIST_DIR" -type f -name "*.dart" 2>/dev/null | wc -l || echo "0")
    if [ "$DART_COUNT" -gt 0 ]; then
        echo "[ERROR] Source code protection triggered: Found $DART_COUNT .dart file(s) inside dist_gh_pages! Removing them..."
        find "$DIST_DIR" -type f -name "*.dart" -delete
    fi
fi

echo "[3/5] Rewriting subpath base-href and injecting live GitHub Pages URLs..."
if [ -n "$PY_CMD" ]; then
"$PY_CMD" -c "
import os, re, json, sys

live_base, live_sim, live_app, live_show, repo_url, gh_repo_name, dist_dir, root_dir, cfg_file = sys.argv[1:10]

dist_idx = os.path.join(dist_dir, 'index.html')
if os.path.exists(dist_idx):
    with open(dist_idx, 'r', encoding='utf-8-sig') as f: idx = f.read()
    sub_base = f'<base href=\"/{gh_repo_name}/\">'
    if re.search(r'<base\s+href=\"[^\"]*\"\s*/?>', idx, flags=re.IGNORECASE):
        idx = re.sub(r'<base\s+href=\"[^\"]*\"\s*/?>', sub_base, idx, flags=re.IGNORECASE)
    else:
        idx = re.sub(r'(<head[^>]*>)', r'\1\n  ' + sub_base, idx, count=1, flags=re.IGNORECASE)
    with open(dist_idx, 'w', encoding='utf-8') as f: f.write(idx)

for sim_path in [os.path.join(dist_dir, 'live_demo.html'), os.path.join(root_dir, 'portfolio', 'presentations', 'live_demo.html')]:
    if os.path.exists(sim_path):
        with open(sim_path, 'r', encoding='utf-8-sig') as f: c = f.read()
        c = re.sub(r'id=\"standaloneLink\"\s+href=\"[^\"]*\"', f'id=\"standaloneLink\" href=\"{live_app}\"', c)
        if 'id=\"liveBadge\"' not in c:
            badge = f'<a id=\"liveBadge\" class=\"btn-link\" href=\"{live_base}/\" target=\"_blank\" style=\"background: rgba(34, 197, 94, 0.15); color: #4ade80; border: 1px solid rgba(34, 197, 94, 0.3);\"><span>● Live on GitHub</span></a>\n      '
            c = c.replace('<div class=\"actions\">', '<div class=\"actions\">\n      ' + badge, 1)
        else:
            c = re.sub(r'id=\"liveBadge\"[^>]*href=\"[^\"]*\"', f'id=\"liveBadge\" class=\"btn-link\" href=\"{live_base}/\"', c)
        with open(sim_path, 'w', encoding='utf-8') as f: f.write(c)

for show_path in [os.path.join(dist_dir, 'showcase.html'), os.path.join(root_dir, 'portfolio', 'presentations', 'showcase_presentation.html')]:
    if os.path.exists(show_path):
        with open(show_path, 'r', encoding='utf-8-sig') as f: c = f.read()
        c = re.sub(r'id=\"navLiveAppLink\"\s+href=\"[^\"]*\"', f'id=\"navLiveAppLink\" href=\"{live_app}\"', c)
        c = re.sub(r'id=\"btnOpenSimulator\"\s+href=\"[^\"]*\"', f'id=\"btnOpenSimulator\" href=\"{live_sim}\"', c)
        c = re.sub(r'id=\"btnLaunchWebApp\"\s+href=\"[^\"]*\"', f'id=\"btnLaunchWebApp\" href=\"{live_app}\"', c)
        with open(show_path, 'w', encoding='utf-8') as f: f.write(c)

if os.path.exists(cfg_file):
    try:
        with open(cfg_file, 'r', encoding='utf-8-sig') as f: cfg = json.load(f)
        cfg['deployment'] = {
            'provider': 'GitHub Pages',
            'repository': repo_url,
            'visibility': 'public',
            'live_base_url': live_base,
            'live_simulator_url': live_sim,
            'standalone_app_url': live_app,
            'showcase_presentation_url': live_show
        }
        with open(cfg_file, 'w', encoding='utf-8') as f: json.dump(cfg, f, indent=2)
        with open(os.path.join(dist_dir, 'demo_config.json'), 'w', encoding='utf-8') as f: json.dump(cfg, f, indent=2)
    except Exception as e:
        print(f'[WARN] Could not update demo_config.json: {e}')
" "$LIVE_BASE" "$LIVE_SIMULATOR" "$LIVE_APP" "$LIVE_SHOWCASE" "$REPO_URL" "$GH_REPO" "$DIST_DIR" "$ROOT_DIR" "$CFG_FILE"
fi

echo ""
if [ "$REUSE_LIVE" -eq 1 ]; then
    echo "[4/5] Skipped local Git commit (existing live demo reused)."
    echo "[5/5] Skipped remote push & Pages creation (already live on GitHub Pages)."
else
    echo "[4/5] Committing to isolated dist_gh_pages repo..."
    cd "$DIST_DIR" || exit 1
    git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" config user.name "Portfolio Deployer"
    git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" config user.email "deploy@portfolio.local"
    git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" add -A
    git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" commit -m "Deploy compiled Flutter Web release with injected live URLs" >/dev/null 2>&1 || true

    git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" remote add origin "$REPO_URL" 2>/dev/null || git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" remote set-url origin "$REPO_URL"

    BRANCH="gh-pages"
    if [ "${DEPLOY_DRY_RUN:-0}" = "1" ]; then
        echo "[DRY-RUN] Skipping git push and GitHub Pages API call."
    else
        echo "[5/5] Pushing compiled bundle to $REPO_URL..."
        if ! git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" push -u origin gh-pages --force; then
            echo "Pushing to branch 'main'..."
            git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" branch -M main
            git --git-dir="$DIST_DIR/.git" --work-tree="$DIST_DIR" push -u origin main --force
            BRANCH="main"
        fi

        if [ "$EXISTING_PAGES_LIVE" -eq 1 ]; then
            echo "[OK] GitHub Pages already enabled for $GH_USER/$GH_REPO (updated content in place)."
        elif [ "$GH_API_MODE" = "cli" ]; then
            echo "Enabling GitHub Pages via gh CLI on $GH_USER/$GH_REPO (branch: $BRANCH)..."
            gh api "repos/$GH_USER/$GH_REPO/pages" -X POST -f "source[branch]=$BRANCH" -f "source[path]=/" >/dev/null 2>&1 || true
        elif [ "$GH_API_MODE" = "rest" ]; then
            echo "Enabling GitHub Pages via REST API on $GH_USER/$GH_REPO (branch: $BRANCH)..."
            PAGES_RES=$(run_gh_rest "ENABLE_PAGES" "$GH_USER" "$GH_REPO" "$BRANCH")
            echo "    Pages Status: $PAGES_RES"
        fi
    fi
fi

echo ""
echo "======================================================================"
echo "  DEPLOYMENT & URL INJECTION COMPLETED SUCCESSFULLY!"
echo "======================================================================"
echo "  * Deployment Engine:        $GH_API_MODE"
echo "  * Target Public Repository: $REPO_URL"
echo "  * Isolated Git Root:        $DIST_DIR/.git"
echo "  * Standalone Web App URL:   $LIVE_APP"
echo "  * Multi-Device Simulator:   $LIVE_SIMULATOR"
echo "  * Engineering Showcase:     $LIVE_SHOWCASE"
echo "======================================================================"
