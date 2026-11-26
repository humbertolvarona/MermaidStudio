#!/bin/bash
set -euo pipefail

APP_NAME="MermaidStudio"
BUNDLE_DIR="${APP_NAME}.app"

echo "Building ${APP_NAME} (release)..."
swift build -c release

BIN_PATH="$(swift build -c release --show-bin-path)/${APP_NAME}"
if [ ! -f "$BIN_PATH" ]; then
    echo "Error: Binary not found at $BIN_PATH"
    exit 1
fi

echo "Assembling ${BUNDLE_DIR}..."
rm -rf "${BUNDLE_DIR}"
mkdir -p "${BUNDLE_DIR}/Contents/MacOS"
mkdir -p "${BUNDLE_DIR}/Contents/Resources"

cp "$BIN_PATH" "${BUNDLE_DIR}/Contents/MacOS/${APP_NAME}"
cp "Resources/Info.plist" "${BUNDLE_DIR}/Contents/Info.plist"
cp "Resources/AppIcon.icns" "${BUNDLE_DIR}/Contents/Resources/AppIcon.icns"
cp "Resources/mermaid_host.html" "${BUNDLE_DIR}/Contents/Resources/mermaid_host.html"
cp "Resources/mermaid.min.js" "${BUNDLE_DIR}/Contents/Resources/mermaid.min.js"

echo "Signing ${BUNDLE_DIR}..."
codesign --force --deep --sign - "${BUNDLE_DIR}"

echo "Done! Built ${BUNDLE_DIR}"
