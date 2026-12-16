#!/bin/bash
# -----------------------------------------------------------------------------
# notarize.sh - Notarize RetroPiskel.app for macOS Gatekeeper
# -----------------------------------------------------------------------------
# Usage: bash scripts/notarize.sh [path/to/RetroPiskel.app]
#
# Prerequisites:
# - App must be signed with Developer ID certificate (run codesign.sh first)
# - Apple Developer account with App Store Connect API access
# - App-specific password created at appleid.apple.com
#
# Environment variables (required):
# - APPLE_ID: Your Apple ID email
# - APPLE_TEAM_ID: Your 10-character Team ID
# - APPLE_APP_PASSWORD: App-specific password (NOT your Apple ID password)
# -----------------------------------------------------------------------------

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

APP_PATH="${1:-$PROJECT_ROOT/dest/desktop/osx-arm64/RetroPiskel.app}"

if [ ! -d "$APP_PATH" ]; then
    echo "Error: App bundle not found at $APP_PATH"
    echo "Usage: bash $0 [path/to/RetroPiskel.app]"
    exit 1
fi

if [ -z "$APPLE_ID" ]; then
    echo "Error: APPLE_ID environment variable not set"
    exit 1
fi

if [ -z "$APPLE_TEAM_ID" ]; then
    echo "Error: APPLE_TEAM_ID environment variable not set"
    exit 1
fi

if [ -z "$APPLE_APP_PASSWORD" ]; then
    echo "Error: APPLE_APP_PASSWORD environment variable not set"
    exit 1
fi

APP_NAME=$(basename "$APP_PATH" .app)
ZIP_PATH="/tmp/${APP_NAME}_notarize.zip"

echo "=== RetroPiskel Notarization ==="
echo "App:     $APP_PATH"
echo "Apple ID: $APPLE_ID"
echo "Team ID:  $APPLE_TEAM_ID"
echo ""

echo "Verifying code signature..."
codesign --verify --deep --strict --verbose=2 "$APP_PATH" || {
    echo "Error: App is not properly signed. Run codesign.sh first."
    exit 1
}

echo "Creating ZIP archive for upload..."
rm -f "$ZIP_PATH"
ditto -c -k --keepParent "$APP_PATH" "$ZIP_PATH"

echo ""
echo "Submitting to Apple notarization service..."
echo "(This may take several minutes)"
echo ""

xcrun notarytool submit "$ZIP_PATH" \
    --apple-id "$APPLE_ID" \
    --team-id "$APPLE_TEAM_ID" \
    --password "$APPLE_APP_PASSWORD" \
    --wait

rm -f "$ZIP_PATH"

echo ""
echo "Stapling notarization ticket..."
xcrun stapler staple "$APP_PATH"

echo ""
echo "Verifying notarization..."
xcrun stapler validate "$APP_PATH"

echo ""
echo "Final Gatekeeper assessment..."
spctl --assess --type exec --verbose "$APP_PATH"

echo ""
echo "=== Notarization Complete ==="
