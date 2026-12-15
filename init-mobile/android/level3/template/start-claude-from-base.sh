#!/usr/bin/env bash
# Starts Claude CLI from the project base folder (one level up), so it loads AGENTS.md and
# the same project memory as sessions started there. Run it from Android Studio's
# Terminal tab: ./start-claude-from-base.sh
# Remote Control is on, so the session also shows in the Claude phone app,
# named after the project folder (e.g. myProject-Android).
#
# Before starting, it updates the base folder's AGENTS.md from SetupCase-CORE, like
# start-claude.sh does. If the download fails or is empty, the local file is kept.
#
# Android Studio is a Flatpak, so its Terminal runs inside the sandbox: no docker,
# no php, and ~/.local/bin is not always on PATH. When the sandbox is allowed to
# reach the host, Claude runs on the host instead. One-time setup for that:
#   flatpak override --user --talk-name=org.freedesktop.Flatpak com.google.AndroidStudio
# (then restart Android Studio). This lets Android Studio run any command on the host.
set -e

BASE="$(cd "$(dirname "$0")/.." && pwd)"
NAME="$(basename "$BASE")-Android"
CLAUDE="$HOME/.local/bin/claude"
[ -x "$CLAUDE" ] || CLAUDE="$(command -v claude || true)"
[ -n "$CLAUDE" ] || { echo "ERROR: Claude CLI not found (looked in ~/.local/bin and PATH)."; exit 1; }

AGENTS_FILE="$BASE/AGENTS.md"
AGENTS_URL="https://raw.githubusercontent.com/undoLogic/setupCase-core/refs/heads/main/AGENTS.md"

update_agents() {
    local temp
    temp="$(mktemp)" || return 1
    echo "SetupCase: checking AGENTS.md..."
    if ! curl --fail --silent --show-error --location --connect-timeout 5 --max-time 20 \
        "$AGENTS_URL" --output "$temp" || [ ! -s "$temp" ]; then
        echo "WARNING: Unable to download AGENTS.md. Keeping the existing local file."
    elif cmp --silent "$temp" "$AGENTS_FILE"; then
        echo "AGENTS.md is already up to date."
    elif cp "$temp" "$AGENTS_FILE"; then
        echo "AGENTS.md updated."
    else
        echo "WARNING: Unable to write $AGENTS_FILE."
    fi
    rm -f "$temp"
}
update_agents || echo "WARNING: AGENTS.md was not checked."

cd "$BASE"
echo "Starting Claude in $BASE (session: $NAME)"

if [ -f /.flatpak-info ]; then
    if flatpak-spawn --host true 2>/dev/null; then
        exec flatpak-spawn --host --watch-bus --directory="$BASE" \
            --env=TERM="${TERM:-xterm-256color}" \
            bash -lc 'exec "$0" --remote-control "$1"' "$CLAUDE" "$NAME"
    fi
    echo "NOTE: running inside the Android Studio sandbox (no docker or php)."
    echo "      For a host shell, see the one-time setup at the top of this script."
fi

exec "$CLAUDE" --remote-control "$NAME"
