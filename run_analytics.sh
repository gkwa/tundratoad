#!/bin/bash

set -euo pipefail

NOTIFIER=/usr/local/bin/terminal-notifier
UV=/Users/mtm/.local/bin/uv
REPO=/Users/mtm/pdev/taylormonacelli/tundratoad
DATA="$REPO/data"
KEENKITTEN=/Users/mtm/pdev/taylormonacelli/keenkitten

on_exit() {
    local code=$?
    if [ "$code" -ne 0 ]; then
        "$NOTIFIER" -title "tundratoad" -message "Analytics FAILED (exit $code)"
    fi
}
trap on_exit EXIT

"$UV" run "$REPO/count_logs.py" "$DATA"
"$UV" run --project "$KEENKITTEN" keenkitten --count "$DATA" | sort -n
"$NOTIFIER" -title "tundratoad" -message "Cleanup complete"
