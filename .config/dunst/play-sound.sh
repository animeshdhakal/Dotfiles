#!/bin/sh
# Play notification sound based on dunst urgency ($5 / DUNST_URGENCY)

urgency="${5:-$DUNST_URGENCY}"

case "$urgency" in
    CRITICAL)
        sound="/usr/share/sounds/freedesktop/stereo/dialog-warning.oga"
        ;;
    NORMAL)
        sound="/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"
        ;;
    *)
        # Keep LOW urgency silent; set a sound path here if you want one
        exit 0
        ;;
esac

[ -f "$sound" ] && pw-play "$sound" >/dev/null 2>&1 &
