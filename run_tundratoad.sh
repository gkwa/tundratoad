#!/bin/bash

set -euo pipefail

NOTIFIER=/usr/local/bin/terminal-notifier
UV=/Users/mtm/.local/bin/uv
RSYNC=/usr/local/bin/tundratoad-rsync
VAULT="/Users/mtm/Documents/Obsidian Vault"
REPO=/Users/mtm/pdev/taylormonacelli/tundratoad
DATA="$REPO/data"
KEENKITTEN=/Users/mtm/pdev/taylormonacelli/keenkitten

on_exit() {
    local code=$?
    if [ "$code" -ne 0 ]; then
        "$NOTIFIER" -title "tundratoad" -message "Cleanup FAILED (exit $code)"
    fi
}
trap on_exit EXIT

# --force/--now bypasses the 8-9am window check and random delay for manual runs
force=false
case "${1:-}" in
    --force | --now)
        force=true
        ;;
esac

if [ "$force" = false ]; then
    # Skip if the machine was asleep through the 8-9am window
    current_minutes=$(( 10#$(date +%H) * 60 + 10#$(date +%M) ))
    window_end=$(( 9 * 60 ))

    if [ "$current_minutes" -ge "$window_end" ]; then
        "$NOTIFIER" -title "tundratoad" -message "Skipped: machine was asleep during 8-9am window"
        exit 0
    fi

    # Random delay spread across the remaining window
    remaining=$(( (window_end - current_minutes) * 60 ))
    sleep $(( RANDOM % remaining ))
fi

# rsync has Full Disk Access via its own TCC grant, so it can read the vault
# even when spawned by a launchd agent (unlike Python, which cannot inherit FDA)
"$RSYNC" \
    --no-recursive \
    --remove-source-files \
    --include="tundratoad-*.json" \
    --exclude="*" \
    "$VAULT/" \
    "$DATA/"

"$UV" run "$REPO/move_logs.py" "$DATA"

"$UV" run --project "$KEENKITTEN" keenkitten --count "$DATA" | sort -n

"$NOTIFIER" -title "tundratoad" -message "Cleanup complete"
