default:
    just --list

build:
    pnpm run build

dev:
    pnpm run dev

install: build
    mkdir -p "/Users/mtm/Documents/Obsidian Vault/.obsidian/plugins/tundratoad"
    cp main.js manifest.json "/Users/mtm/Documents/Obsidian Vault/.obsidian/plugins/tundratoad/"

run:
    /Users/mtm/pdev/taylormonacelli/tundratoad/run_tundratoad.sh --force

install-plist:
    chmod +x /Users/mtm/pdev/taylormonacelli/tundratoad/run_tundratoad.sh
    ln -sf /Users/mtm/pdev/taylormonacelli/tundratoad/com.taylormonacelli.tundratoad.plist \
        /Users/mtm/Library/LaunchAgents/com.taylormonacelli.tundratoad.plist
    launchctl load /Users/mtm/Library/LaunchAgents/com.taylormonacelli.tundratoad.plist

uninstall-plist:
    launchctl unload /Users/mtm/Library/LaunchAgents/com.taylormonacelli.tundratoad.plist
    rm -f /Users/mtm/Library/LaunchAgents/com.taylormonacelli.tundratoad.plist

plist-status:
    launchctl list | grep tundratoad || echo "not loaded"

install-rsync:
    cp $(brew --prefix rsync)/bin/rsync /usr/local/bin/tundratoad-rsync
    @echo "If FDA was previously granted, it still applies — the path did not change."
    @echo "If this is a first install, grant FDA to /usr/local/bin/tundratoad-rsync in:"
    @echo "  System Preferences → Privacy & Security → Full Disk Access"
