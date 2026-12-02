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
    sleep $(( RANDOM % 300 ))
fi

# rsync has Full Disk Access via its own TCC grant, so it can read the vault
# even when spawned by a launchd agent (unlike Python, which cannot inherit FDA)
"$RSYNC" \
    --dirs \
    --remove-source-files \
    --include="tundratoad-*.json" \
    --exclude="*" \
    "$VAULT/" \
    "$VAULT/.tundratoad/" \
    "$DATA/"

"$UV" run "$REPO/count_logs.py" "$DATA"

"$UV" run --project "$KEENKITTEN" keenkitten --count "$DATA" | sort -n

"$NOTIFIER" -title "tundratoad" -message "Cleanup complete"
