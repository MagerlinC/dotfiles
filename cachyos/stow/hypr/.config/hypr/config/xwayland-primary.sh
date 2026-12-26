#!/bin/sh
# Make the ultrawide the XWayland primary output.
# Hyprland doesn't set an XWayland primary, so X11/Proton games treat whichever
# output XWayland lists first as the main display. If the 16:9 LG wins at boot,
# games like Deadlock only offer its resolutions (e.g. 2560x1080 for 21:9).
# The monitor is matched by EDID description, since the connector name can change.

DESC="AOC AG352UCG"

# XWayland may start lazily; wait up to ~30s for it to answer.
i=0
until xrandr --current >/dev/null 2>&1; do
    i=$((i + 1))
    [ "$i" -ge 30 ] && exit 1
    sleep 1
done

output=$(hyprctl monitors -j | jq -r --arg d "$DESC" '.[] | select(.description | startswith($d)) | .name' | head -n1)
[ -n "$output" ] && xrandr --output "$output" --primary
