#!/bin/sh
# Toggle whether the PoE trade overlay may take focus: Awakened PoE Trade (PoE 1)
# or Exiled Exchange 2 (PoE 2), whichever is running.
# Its window is an invisible full-monitor overlay that grabs focus whenever
# the game is focused, so by default it's no_focus (see windowrules.lua). Toggle it
# on to click in the price-check popup / settings, then off to return to the game.

addr() { hyprctl clients -j | jq -r ".[] | select(.class | test(\"$1\")) | .address" | head -n1; }

apt=$(addr '^(awakened-poe-trade|Awakened PoE Trade|exiled-exchange-2|Exiled Exchange 2)$')
[ -n "$apt" ] || { notify-send -a "PoE Trade" "No PoE trade overlay is running"; exit 1; }

set_nofocus() {
    hyprctl dispatch "hl.dsp.window.set_prop({ window = \"address:$apt\", prop = \"no_focus\", value = \"$1\" })" >/dev/null
}

if [ "$(hyprctl getprop "address:$apt" no_focus)" = "true" ]; then
    set_nofocus 0
    notify-send -a "PoE Trade" -t 2000 "Overlay interactive" "Press again to return to the game"
else
    set_nofocus 1
    # PoE 1 (238960) or PoE 2 (2694490)
    poe=$(addr '^steam_app_(238960|2694490)$')
    [ -n "$poe" ] && hyprctl dispatch "hl.dsp.focus({ window = \"address:$poe\" })" >/dev/null
    notify-send -a "PoE Trade" -t 2000 "Overlay locked" "Game has focus"
fi
