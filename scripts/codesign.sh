#!/bin/bash
# -----------------------------------------------------------------------------
# codesign.sh - Sign a RetroPiskel.app NW.js bundle for macOS distribution
# -----------------------------------------------------------------------------
# Usage: bash scripts/codesign.sh [path/to/RetroPiskel.app]
#
# Prerequisites:
# - Apple Developer account with "Developer ID Application" certificate
# - Certificate installed in Keychain
#
# Environment variables (optional):
# - CODESIGN_IDENTITY: Signing identity (default: auto-detect Developer ID)
# - ENTITLEMENTS: Path to entitlements file (default: ./RetroPiskel.entitlements)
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

if [ -z "$CODESIGN_IDENTITY" ]; then
    CODESIGN_IDENTITY=$(security find-identity -v -p codesigning |
        grep "Developer ID Application" |
        head -1 |
        awk -F'"' '{print $2}')

    if [ -z "$CODESIGN_IDENTITY" ]; then
        echo "Error: No Developer ID Application certificate found."
        echo "Install your certificate or set CODESIGN_IDENTITY environment variable."
        exit 1
    fi
fi

ENTITLEMENTS="${ENTITLEMENTS:-$PROJECT_ROOT/RetroPiskel.entitlements}"

if [ -f "$ENTITLEMENTS" ]; then
    ENTITLEMENTS_ARG="--entitlements $ENTITLEMENTS"
else
    echo "Warning: Entitlements file not found at $ENTITLEMENTS"
    echo "Proceeding without entitlements..."
    ENTITLEMENTS_ARG=""
fi

echo "=== RetroPiskel Code Signing ==="
echo "App:          $APP_PATH"
echo "Identity:     $CODESIGN_IDENTITY"
echo "Entitlements: ${ENTITLEMENTS:-none}"
echo ""

sign_item() {
    echo "  Signing: $1"
    # shellcheck disable=SC2086
    codesign --force --options runtime --timestamp \
        $ENTITLEMENTS_ARG \
        --sign "$CODESIGN_IDENTITY" "$1"
}

# Remove any existing signatures on the app bundle.
echo "Removing existing signatures..."
codesign --remove-signature "$APP_PATH" 2>/dev/null || true

# Sign inside-out: dylibs first, then helper apps, then frameworks, then app.
echo "Signing nested dylibs..."
while IFS= read -r -d '' lib; do
    sign_item "$lib"
done < <(find "$APP_PATH/Contents" -type f \( -name "*.dylib" -o -name "*.so" \))

echo "Signing helper apps..."
while IFS= read -r -d '' helper; do
    sign_item "$helper"
done < <(find "$APP_PATH/Contents/Frameworks" -type d -name "*.app" -prune)

echo "Signing frameworks..."
while IFS= read -r -d '' framework; do
    sign_item "$framework"
done < <(find "$APP_PATH/Contents/Frameworks" -type d -name "*.framework" -prune)

echo "Signing main app bundle..."
# shellcheck disable=SC2086
codesign --force --options runtime --timestamp \
    $ENTITLEMENTS_ARG \
    --sign "$CODESIGN_IDENTITY" "$APP_PATH"

echo ""
echo "Verifying signature..."
codesign --verify --deep --strict --verbose=2 "$APP_PATH"

echo ""
echo "Checking Gatekeeper acceptance..."
spctl --assess --type exec --verbose "$APP_PATH" || {
    echo ""
    echo "Note: Gatekeeper check failed before notarization. Run notarize.sh next."
}

echo ""
echo "=== Signing Complete ==="
