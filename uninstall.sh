#!/usr/bin/env bash
# Remove the dev-cleanup CLI and launchd agent. Leaves your config in
# ~/.config/dev-cleanup untouched.
set -e

BINDIR="${BINDIR:-$HOME/.local/bin}"
rm -f "$BINDIR/dev-cleanup" && echo "Removed $BINDIR/dev-cleanup"

if [ "$(uname)" = "Darwin" ]; then
  PLIST="$HOME/Library/LaunchAgents/com.dev-cleanup.check.plist"
  if [ -f "$PLIST" ]; then
    launchctl unload "$PLIST" 2>/dev/null || true
    rm -f "$PLIST"
    echo "Removed launchd agent"
  fi
fi
echo "Done. Config kept at ~/.config/dev-cleanup (delete it manually if you want)."
