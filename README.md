# dev-cleanup

A small command that reclaims disk space from stale git worktrees and build caches, shows you where your disk went, and warns you before it fills up. One self-contained bash script, no dependencies.

If you use `git worktree` heavily, each worktree drags its own `node_modules` and build cache. A few dozen of them quietly eat hundreds of gigabytes. This finds the ones whose branch is already merged and whose tree is clean, removes just those, and clears regenerable caches.

## What it does

- **Reports** what's reclaimable without touching anything.
- **Cleans** on demand: removes merged + clean worktrees and clears `.turbo`, npm, and pnpm caches.
- **Shows** a visual dashboard (a generated HTML page) of used/free space, where it all went, and per-repo worktree stats.
- **Warns** you with a macOS notification when free space drops below a threshold (via a launchd agent).

## Install

```bash
git clone https://github.com/HimanshuJain04/dev-cleanup.git
cd dev-cleanup
./install.sh
```

This copies `dev-cleanup` to `~/.local/bin` and, on macOS, installs a launchd agent that runs the low-disk check every 4 hours. If `~/.local/bin` isn't on your `PATH`, the installer tells you how to add it.

## Usage

```
dev-cleanup                 Report only (deletes nothing)
dev-cleanup ui [--rescan]   Open the visual dashboard (--rescan remaps "where it goes")
dev-cleanup --go            Fetch, remove merged+clean worktrees, clear caches
dev-cleanup --worktrees-only   Only remove worktrees
dev-cleanup --caches-only      Only clear caches
dev-cleanup --check         Notify if free space is below the threshold
dev-cleanup --help
```

The default (no arguments) only prints a report. Nothing is deleted until you run `--go`.

## How it decides what to remove

A worktree is removed only when **both** are true:

1. Its branch is merged into the repo's base branch (`origin/dev`, `origin/main`, or `origin/master`, auto-detected).
2. Its working tree is clean (no uncommitted or untracked changes).

`--go` runs `git fetch` first so "merged" is accurate. Branches detected as merged via squash can show as unmerged and are kept. That's deliberate: when in doubt, it keeps.

## What it never does

- Never uses `git worktree remove --force`. Git itself refuses to drop a dirty worktree, so uncommitted work is safe twice over.
- Never deletes a branch. Only the working-directory copy goes. Re-add it anytime with `git worktree add`.
- Never touches personal files. Big media in `~/Desktop` or `~/Downloads` is shown in the report, never removed.

Caches it clears (`.turbo`, npm cache, pnpm store) are all regenerated on the next build or install.

## Dashboard

`dev-cleanup ui` generates `~/.cache/dev-cleanup/dashboard.html` and opens it. It shows a storage gauge, a "where it goes" map of your biggest directories, a per-repo table of removable worktrees, and cache sizes. The disk map is cached because a full scan takes a few minutes; `--rescan` refreshes it.

## Configuration

Config lives at `~/.config/dev-cleanup/config` and is plain bash, created on first run:

```bash
THRESHOLD_GB=40                        # notify when free space drops below this
REPOS=()                               # extra repos outside the search roots
SEARCH_ROOTS=("$HOME" "$HOME/codes")   # auto-discovery looks here (max depth 3)
SCAN_MAX_AGE_HOURS=24                  # re-map the disk if the scan is older than this
```

Repos are auto-discovered under `SEARCH_ROOTS`, so new projects are covered without editing anything. Add a repo to `REPOS` only if it lives elsewhere.

## Uninstall

```bash
./uninstall.sh
```

Removes the CLI and the launchd agent. Your config is left in place.

## Requirements

- macOS (the dashboard uses `open`, the alert uses launchd and `osascript`). The CLI itself is portable bash and works on Linux; the notification piece is macOS-only.
- `git`, and `bash` 3.2 or newer (the stock macOS bash is fine).

## License

MIT
