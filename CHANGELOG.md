# Changelog

## Unreleased

### Fixed

- launchd vault access broken by macOS TCC responsible-process tracking

### Changed

- Split launchd setup into two jobs: `com.taylormonacelli.tundratoad` runs
  `tundratoad-rsync` directly (no bash wrapper) so TCC checks the binary's own
  FDA grant; `com.taylormonacelli.tundratoad.analytics` runs count_logs /
  keenkitten / notify via WatchPaths on the data directory
- Redirect launchd stdout/stderr from `/tmp` to `~/Library/Logs/` so logs
  survive reboots; add `newsyslog` config to rotate and compress them

### Added

- `run_analytics.sh` — analytics steps extracted from `run_tundratoad.sh` for
  use by the analytics launchd job
- `com.taylormonacelli.tundratoad.analytics.plist` — WatchPaths-triggered job
  for the analytics step
- `RunAtLoad true` on `com.taylormonacelli.tundratoad` so the rsync job fires
  at login, catching up any run missed while the machine was off or sleeping
- `com.taylormonacelli.tundratoad.newsyslog.conf` — rotates and compresses
  all four log files daily, keeping 5 generations

## Previous

- Rename `move_logs.py` to `count_logs.py`
- Remove morning window check; keep fixed jitter
- Add `--force` / `--now` flags to bypass jitter on manual runs
- Use dedicated `tundratoad-rsync` binary for stable FDA grant
- Add launchd plist for 8am daily cleanup
- Add `run_tundratoad.sh` wrapper script
- Add `move_logs.py` / `count_logs.py` to relocate event logs out of vault
- Track rename events with `fromPath` and `toPath`
