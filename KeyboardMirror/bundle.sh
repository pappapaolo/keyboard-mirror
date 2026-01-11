#!/bin/bash
set -e

APP_NAME="KeyboardMirror"
BUNDLE_ID="com.paolopuglielli.keyboardmirror.v2"
OUTPUT_DIR="Apps"
APP_DIR="$OUTPUT_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "🚀 Building Release Binary..."
swift build -c release

echo "📦 Creating Bundle Structure..."
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "📋 Copying Executable..."
cp .build/release/KeyboardMirror "$MACOS_DIR/$APP_NAME"

echo "📄 Creating Info.plist..."
cat > "$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

if [ -f "KeyboardMirror.icns" ]; then
    echo "🎨 Copying Icon..."
    cp "KeyboardMirror.icns" "$RESOURCES_DIR/AppIcon.icns"
fi

echo "🔐 Signing App (Ad-Hoc)..."
codesign --force --deep --sign - "$APP_DIR"

echo "✅ App Bundled at: $APP_DIR"
echo "⚠️  NOTE: Re-bundling changes the app signature. You may need to grant permissions again."
echo "👉 You must run: open $APP_DIR"
