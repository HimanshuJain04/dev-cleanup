#!/usr/bin/env bash
# Install dev-cleanup: copy the CLI to BINDIR and (on macOS) install a
# launchd agent that checks free space every 4 hours.
set -e

BINDIR="${BINDIR:-$HOME/.local/bin}"
SRC="$(cd "$(dirname "$0")" && pwd)/dev-cleanup"
DEST="$BINDIR/dev-cleanup"

mkdir -p "$BINDIR"
install -m 0755 "$SRC" "$DEST"
echo "Installed CLI: $DEST"

case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) echo "NOTE: $BINDIR is not on your PATH. Add it to your shell profile:"
     echo "  export PATH=\"$BINDIR:\$PATH\"" ;;
esac

if [ "$(uname)" = "Darwin" ]; then
  AGENT_DIR="$HOME/Library/LaunchAgents"
  PLIST="$AGENT_DIR/com.dev-cleanup.check.plist"
  mkdir -p "$AGENT_DIR" "$HOME/.cache/dev-cleanup"
  cat > "$PLIST" <<PLISTEOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.dev-cleanup.check</string>
  <key>ProgramArguments</key>
  <array>
    <string>$DEST</string>
    <string>--check</string>
  </array>
  <key>StartInterval</key>
  <integer>14400</integer>
  <key>RunAtLoad</key>
  <true/>
  <key>StandardOutPath</key>
  <string>$HOME/.cache/dev-cleanup/check.log</string>
  <key>StandardErrorPath</key>
  <string>$HOME/.cache/dev-cleanup/check.log</string>
</dict>
</plist>
PLISTEOF
  launchctl unload "$PLIST" 2>/dev/null || true
  launchctl load -w "$PLIST"
  echo "Installed launchd agent: $PLIST (runs 'dev-cleanup --check' every 4h)"
fi

echo
echo "Done. Try:  dev-cleanup        (report)"
echo "            dev-cleanup ui     (dashboard)"
echo "            dev-cleanup --go   (clean)"
