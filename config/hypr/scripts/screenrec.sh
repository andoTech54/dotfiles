#!/usr/bin/env bash

# Import user session environment for Wayland
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/1000}"
export PATH="$PATH:/usr/bin:/usr/local/bin"

VID_DIR="/home/tony/.local/share/screen-recordings"
LOG_FILE="/tmp/screenrec.log"
mkdir -p "$VID_DIR"

# Toggle off if already running
if pgrep -x "wl-screenrec" > /dev/null || pgrep -x "wf-recorder" > /dev/null; then
    pkill -SIGINT wl-screenrec 2>/dev/null
    pkill -SIGINT wf-recorder 2>/dev/null
    notify-send "Screen Recording" "Recording stopped and saved to $VID_DIR" -i video-x-generic
    exit 0
fi

# Start recording immediately (full screen)
FILENAME="$VID_DIR/hyprland-demo-$(date +'%Y%m%d_%H%M%S').mp4"
notify-send "Screen Recording" "Starting recording..." -i video-x-generic

if command -v wl-screenrec >/dev/null 2>&1; then
    wl-screenrec --codec avc --filename "$FILENAME" --low-power off > "$LOG_FILE" 2>&1 &
else
    wf-recorder -f "$FILENAME" > "$LOG_FILE" 2>&1 &
fi