#!/bin/bash
# Installs NotchKit into /Applications from the latest release.
#
#   curl -fsSL https://notch.caleblivingstone.xyz/install.sh | bash
#
# Downloading with curl doesn't mark the app as quarantined, so macOS won't
# ask you to confirm it the first time it opens.
set -euo pipefail

URL="https://github.com/Caystone99/notchkit-site/releases/latest/download/NotchKit.dmg"
DEST="${NOTCHKIT_DEST:-/Applications}"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "NotchKit is a Mac app." >&2; exit 1
fi
if [[ "$(uname -m)" != "arm64" ]]; then
  echo "NotchKit needs a Mac with Apple silicon (M1 or later)." >&2; exit 1
fi
major="$(sw_vers -productVersion | cut -d. -f1)"
if (( major < 14 )); then
  echo "NotchKit needs macOS 14 or later." >&2; exit 1
fi

work="$(mktemp -d)"
mount="$work/mount"
cleanup() { hdiutil detach "$mount" -quiet 2>/dev/null || true; rm -rf "$work"; }
trap cleanup EXIT

echo "Downloading NotchKit…"
curl -fL --progress-bar "$URL" -o "$work/NotchKit.dmg"

mkdir -p "$mount"
hdiutil attach -nobrowse -readonly -mountpoint "$mount" "$work/NotchKit.dmg" -quiet

echo "Installing to ${DEST}…"
pkill -x NotchKit 2>/dev/null && sleep 1 || true
rm -rf "$DEST/NotchKit.app"
cp -R "$mount/NotchKit.app" "$DEST/"
xattr -dr com.apple.quarantine "$DEST/NotchKit.app" 2>/dev/null || true

if [[ -z "${NOTCHKIT_NO_OPEN:-}" ]]; then
  open "$DEST/NotchKit.app"
fi
echo "Done. NotchKit is in $DEST. Hover the notch (or the pill in your menu bar) to open it."
