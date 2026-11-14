#!/usr/bin/env bash
# FlutterFolio -- Interactive Live Demo Launcher (Unix/macOS)
echo "======================================================================"
echo "  FlutterFolio -- Interactive Multi-Device Live Demo Launcher"
echo "======================================================================"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$SCRIPT_DIR" || exit 1

# If launched inside scripts or interactive_demo, go up to portfolio_assets root
if [ -d "../portfolio" ]; then
    cd ..
fi

ROOT_DIR="$(pwd)"
PORT=5055
APP_URL="http://localhost:$PORT/portfolio/presentations/live_demo.html"

# Detect working python binary
PY_CMD=""
if command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then
    PY_CMD="python3"
elif command -v python >/dev/null 2>&1 && python --version >/dev/null 2>&1; then
    PY_CMD="python"
fi

# Dynamic Initial Route Resolution from demo_config.json
INIT_ROUTE=""
CFG_FILE="$ROOT_DIR/interactive_demo/demo_config.json"
if [ -f "$CFG_FILE" ] && [ -n "$PY_CMD" ]; then
    INIT_ROUTE=$("$PY_CMD" -c "import json, sys; d=json.load(open(sys.argv[1], encoding='utf-8-sig')); print(d.get('initialRoute', ''))" "$CFG_FILE" 2>/dev/null || echo "")
fi

if [ -n "$INIT_ROUTE" ] && [ "$INIT_ROUTE" != "/" ]; then
    if [[ "$INIT_ROUTE" == \#* ]]; then
        STANDALONE_URL="http://localhost:$PORT/interactive_demo/web/index.html${INIT_ROUTE}"
    elif [[ "$INIT_ROUTE" == /* ]]; then
        STANDALONE_URL="http://localhost:$PORT/interactive_demo/web/index.html#/${INIT_ROUTE:1}"
    else
        STANDALONE_URL="http://localhost:$PORT/interactive_demo/web/index.html#/${INIT_ROUTE}"
    fi
else
    STANDALONE_URL="http://localhost:$PORT/interactive_demo/web/index.html"
fi

echo "Starting lightweight local HTTP server on port $PORT..."
echo "  * Live Simulator: $APP_URL"
echo "  * Standalone App: $STANDALONE_URL"
echo ""

# Launch browser after 1 second delay in background
( sleep 1 && ( open "$APP_URL" || xdg-open "$APP_URL" || sensible-browser "$APP_URL" ) ) 2>/dev/null &

if [ -n "$PY_CMD" ]; then
    "$PY_CMD" -m http.server $PORT
else
    echo "[ERROR] Neither python3 nor python was found in PATH."
    exit 1
fi
