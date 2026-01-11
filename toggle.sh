#!/bin/bash

APP_PATH="/Users/paolopuglielli/.gemini/antigravity/scratch/keyboard-mirror/KeyboardMirror/Apps/KeyboardMirror.app"

# Open a new instance (-n).
# The native app's AppDelegate handles the toggle logic:
# - If running: New instance kills the old one and exits.
# - If not running: New instance starts up.
open -n "$APP_PATH"

