#!/bin/bash
set -e

echo "💀 Killing old KeyboardMirror processes..."
pkill -f KeyboardMirror || true

APP_PATH="Apps/KeyboardMirror.app"

echo "🚀 Running KeyboardMirror (Terminal Mode)..."
echo "👉 Logs are located at: tail -f /tmp/keyboard_mirror_debug.log"

# Build and Bundle
./bundle.sh

echo "🚀 Running KeyboardMirror (Bundled)..."
echo "👉 Logs are located at: tail -f /tmp/keyboard_mirror_debug.log"

# Run the Bundled App (ensures Permissions & BundleID work)
open -n Apps/KeyboardMirror.app

