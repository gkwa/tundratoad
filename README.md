# tundratoad

Obsidian plugin that logs file-open events as JSON files in the vault's `.tundratoad/` folder.

Each time a file is opened in Obsidian, one JSON file is written:

```
.tundratoad/tundratoad-<uuidv7>.json
```

Obsidian does not index dot-folders, so the records stay out of the recent-files list the quick switcher shows.

The UUID v7 prefix encodes the creation timestamp, so files sort lexicographically in event order.

## Record format

```json
{
  "path": "folder/note.md",
  "ts": 1746700000000,
  "isoDate": "2026-05-08T12:00:00.000Z",
  "vaultName": "Obsidian Vault",
  "eventType": "open"
}
```

## Events tracked

- `open` — user opens a file in the workspace
- `write` — vault writes to a file
- `delete` — vault deletes a file

## Build and install

```sh
just install
```

Copies `main.js` and `manifest.json` to `.obsidian/plugins/tundratoad/` in the vault.

Enable the plugin under Settings → Community plugins → Tundra Toad.

## Vault cleanup workflow

Over time the event logs accumulate in `.tundratoad/` and inflate the file count seen by SyncThing, which causes Obsidian to crash on mobile.

The actual relocation is done by the `rsync --remove-source-files` step in `run_tundratoad.sh`, which moves the `tundratoad-*.json` files out of `.tundratoad/`, plus any an older plugin build left in the vault root, and into `data/`.

`count_logs.py` reports how many logs now live in the destination:

```sh
uv run count_logs.py data
```

Query the relocated logs with keenkitten to rank notes by access frequency:

```sh
keenkitten /path/to/tundratoad/data
```

See [keenkitten](https://github.com/taylormonacelli/keenkitten) for full usage.

## Automated daily cleanup (launchd)

A launchd agent runs the cleanup automatically at a random time between 8 and 9am.

If the machine is asleep at 8am, launchd fires when it next wakes.

The script then checks whether it is already past 9am.

If so, it skips and notifies via terminal-notifier rather than running late.

On success or failure, terminal-notifier displays a banner notification.

### Run on demand

Pass `--force` (or `--now`) to bypass the 8-9am window check and the random delay:

```sh
just run
```

Or invoke the script directly:

```sh
./run_tundratoad.sh --force
```

Logs are written to `/tmp/tundratoad.stdout.log` and `/tmp/tundratoad.stderr.log`.

### Install

```sh
just install-plist
```

This symlinks the plist into `~/Library/LaunchAgents/` and loads it.

### Check status

```sh
just plist-status
```

Or inspect the last exit code directly:

```sh
launchctl list com.taylormonacelli.tundratoad
```

The `LastExitStatus` field is `0` on success and non-zero on failure.

View recent output:

```sh
cat /tmp/tundratoad.stdout.log
cat /tmp/tundratoad.stderr.log
```

### Uninstall

```sh
just uninstall-plist
```

This unloads the agent and removes the symlink from `~/Library/LaunchAgents/`.
