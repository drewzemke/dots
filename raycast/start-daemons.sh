#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Start Daemons
# @raycast.mode silent

# Optional parameters:
# @raycast.packageName System

osascript <<'EOF'
tell application "Ghostty" to activate
delay 0.5
tell application "System Events"
    tell process "Ghostty"
        click menu item "New Window" of menu "File" of menu bar 1
        delay 1
        keystroke "bash -c 'sudo pkill -x kanata 2>/dev/null; nohup sudo $HOME/.cargo/bin/kanata --cfg $HOME/.config/kanata/config.kbd >/dev/null 2>&1 & disown; pkill -x army 2>/dev/null; nohup $HOME/.nix-profile/bin/army run </dev/null >/dev/null 2>&1 & disown; exit'"
        key code 36
    end tell
end tell
EOF
