#!/bin/bash

# build_vile.sh
# Automates the creation of Vile.app for macOS

set -e

PROJECT_DIR="macos/Vile"
APP_NAME="Vile"
BUNDLE_NAME="${APP_NAME}.app"

echo "🚀 Building Vile for macOS..."

# 1. Navigate to project directory
cd "$PROJECT_DIR"

# 2. Build the binary in Release mode
swift build -c release

# 3. Clean up any previous build
rm -rf "$BUNDLE_NAME"

# 4. Create the .app bundle structure
echo "📂 Creating application bundle structure..."
mkdir -p "${BUNDLE_NAME}/Contents/MacOS"
mkdir -p "${BUNDLE_NAME}/Contents/Resources"

# 5. Copy the compiled binary
cp ".build/release/${APP_NAME}" "${BUNDLE_NAME}/Contents/MacOS/${APP_NAME}"

# 6. Create Info.plist
echo "📝 Generating Info.plist..."
cat <<EOF > "${BUNDLE_NAME}/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.vile.privacy</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "✅ Success! ${BUNDLE_NAME} has been created in ${PROJECT_DIR}."
echo "👉 You can now double-click ${PROJECT_DIR}/${BUNDLE_NAME} to launch Vile."
