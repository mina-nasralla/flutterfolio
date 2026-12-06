#!/usr/bin/env bash
# FlutterFolio -- Open Terminal Inside Ready-to-Upload Web Build Folder (100% Manual)
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
if [ -d "$SCRIPT_DIR/dist_gh_pages" ]; then
    BUILD_DIR="$SCRIPT_DIR/dist_gh_pages"
elif [ -d "$SCRIPT_DIR/../dist_gh_pages" ]; then
    BUILD_DIR="$( cd "$SCRIPT_DIR/../dist_gh_pages" && pwd )"
else
    echo "[ERROR] dist_gh_pages folder not found!"
    exit 1
fi

cd "$BUILD_DIR" || exit 1
echo "======================================================================"
echo "  FlutterFolio -- Ready-to-Upload Web Build Folder (100% Manual)"
echo "======================================================================"
echo ""
echo "  Full Path: $BUILD_DIR"
echo ""
echo "  Nothing has been committed or pushed automatically."
echo "  Run your own git commands manually here after creating your repo:"
echo ""
echo "    git init -b main"
echo "    git add ."
echo "    git commit -m \"Publish Flutter Web demo\""
echo "    git remote add origin https://github.com/<username>/<repo-name>.git"
echo "    git push -u origin main"
echo "======================================================================"
exec "${SHELL:-/bin/bash}"
