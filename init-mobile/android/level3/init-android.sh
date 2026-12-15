#!/usr/bin/env bash
# Copies template/ into <project root>/sourceFilesAndroid/ and links docs/ and AGENTS.md into it,
# so they can be opened from Android Studio. Run once per project.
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

# Relative links, so they work on any checkout. They point at the real files, not copies.
for item in docs AGENTS.md; do
    if [ -e "$PROJECT_ROOT/$item" ]; then
        ln -s "../$item" "$TARGET/$item"
        echo "Linked $item"
    else
        echo "Skipped link: no $item in $PROJECT_ROOT"
    fi
done

cat <<EOF

Done. Next steps (README.md, section 2):
  1. Android Studio: File > Open > $TARGET and let Gradle sync finish.
  2. Set the package name (com.setupcase.starter -> com.<company>.<app>), in two places:
       a. app/build.gradle.kts: the lines namespace = "..." and applicationId = "..."
       b. the code folders com/setupcase/starter: Studio's Refactor > Rename
     Step-by-step: init-mobile/android/level3/README.md, section 2.
  3. Set the app name in app/src/main/res/values/strings.xml.
  4. Set minSdk in app/build.gradle.kts and note it in the project docs.
  5. To see docs and AGENTS.md in Studio, switch the Project panel from Android to Project.
  6. To start Claude from Studio's Terminal: ./start-claude-from-base.sh
EOF
