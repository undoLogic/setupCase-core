#!/bin/sh
# NOT TESTED since the move to init-desktopApp/template (2026-12-14). See README.md.
# Copies template/ into <project root>/desktopApp_NEW and installs dependencies with Poetry.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"   # init-desktopApp -> root
TEMPLATE_DIR="$SCRIPT_DIR/template"
TARGET_DIR="$PROJECT_ROOT/desktopApp_NEW"

[ -d "$TEMPLATE_DIR" ] || { echo "ERROR: template not found: $TEMPLATE_DIR"; exit 1; }
[ ! -e "$TARGET_DIR" ] || { echo "ERROR: $TARGET_DIR already exists. Rename or remove it first."; exit 1; }

# 1. Copy template
cp -R "$TEMPLATE_DIR" "$TARGET_DIR"

# 2. Select runtime
cd "$TARGET_DIR/runtime/python"

# 3. Setup environment
poetry install

echo "Done. Start it with: cd $TARGET_DIR/runtime/python && poetry run python -m app.main"
