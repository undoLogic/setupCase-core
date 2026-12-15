#!/usr/bin/env bash
# Copies template/ into <project root>/sourceFilesAndroid/. Run once per project.
# Never overwrites: stops if sourceFilesAndroid/ already exists. See README.md, section 2.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"   # level3 -> android -> init-mobile -> root
TEMPLATE="$SCRIPT_DIR/template"
TARGET="$PROJECT_ROOT/sourceFilesAndroid"

[ -d "$TEMPLATE" ] || { echo "ERROR: $TEMPLATE not found."; exit 1; }
[ -e "$TARGET" ] && { echo "ERROR: $TARGET already exists. Nothing copied."; exit 1; }

echo "Copying template to $TARGET ..."
cp -a "$TEMPLATE" "$TARGET"

# Leftovers if the template was ever opened in Studio by mistake.
rm -rf "$TARGET/.gradle" "$TARGET/.kotlin" "$TARGET/.idea" "$TARGET/build" "$TARGET/app/build" "$TARGET/local.properties"

cat <<EOF

Done. Next steps (README.md, section 2):
  1. Android Studio: File > Open > $TARGET and let Gradle sync finish.
  2. Set the package name (com.setupcase.starter -> com.<company>.<app>), in two places:
       a. app/build.gradle.kts: the lines namespace = "..." and applicationId = "..."
       b. the code folders com/setupcase/starter: Studio's Refactor > Rename
     Step-by-step: init-mobile/android/level3/README.md, section 2.
  3. Set the app name in app/src/main/res/values/strings.xml.
  4. Set minSdk in app/build.gradle.kts and note it in the project docs.
EOF
