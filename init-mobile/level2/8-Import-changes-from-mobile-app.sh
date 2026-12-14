#!/bin/sh
# NOT TESTED since the move to init-mobile/level2 (2026-12-14). See README.md.
# Copies improvements made in <project root>/mobile-app back into this template.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"   # level2 -> init-mobile -> root
APP="$PROJECT_ROOT/mobile-app"

[ -d "$APP" ] || { echo "ERROR: $APP not found."; exit 1; }

# src sub-structure
rsync -av "$APP/src/." "$SCRIPT_DIR/src/."

# root-level config files (skipped if the app does not have them)
for f in vite.config.ts tsconfig.json capacitor.config.ts .gitignore README.md; do
  if [ -f "$APP/$f" ]; then
    rsync -av "$APP/$f" "$SCRIPT_DIR/"
  else
    echo "skip: $f not in $APP"
  fi
done
