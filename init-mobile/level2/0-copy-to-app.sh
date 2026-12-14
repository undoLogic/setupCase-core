#!/bin/sh
# NOT TESTED since the move to init-mobile/level2 (2026-12-14). See README.md.
# Copies this template into <project root>/mobile-app and installs dependencies.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"   # level2 -> init-mobile -> root
TARGET="$PROJECT_ROOT/mobile-app"

[ -d "$TARGET" ] || { echo "ERROR: $TARGET not found. Create it first (see README.md, step 1)."; exit 1; }

echo "Applying mobile template to $TARGET ..."
rsync -av \
  --exclude=0-copy-to-app.sh \
  --exclude=8-Import-changes-from-mobile-app.sh \
  "$SCRIPT_DIR/" "$TARGET/"

cd "$TARGET"
npm install
