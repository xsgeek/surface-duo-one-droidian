#!/bin/bash
# On the phone as root, awake and unlocked, 1Password closed, about 25 s: do small changes spoil the one-screen picture?
# (2026-12-24: a notification or the clock scrambled it and hid the home bar; phoc 0033.) Works folded or open; back to how it was after.
# A test notification is shown and goes. Then every picture must be the one after a full redraw, but for the clock.
pgrep -fi 1password >/dev/null && { echo "1PASSWORD_OPEN: close it first"; exit 1; }
U="runuser -u droidian -- env XDG_RUNTIME_DIR=/run/user/32011 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/32011/bus WAYLAND_DISPLAY=wayland-0"
R() { $U wlr-randr --output HWCOMPOSER-1 "$@"; }
[ "$(cat /sys/class/drm/card0-DSI-2/dpms)" = On ] || { echo "SCREEN_OFF: wake it first"; exit 1; }
$U wlr-randr | grep -q '1350x1800.*current' || { trap 'R --custom-mode 2784x1800@60' EXIT; R --custom-mode 1350x1800@60; sleep 6; }
T=/tmp/redraw; rm -rf $T; mkdir -m 777 $T; shots() { for i in 1 2 3 4 5 6; do $U grim -s 0.5 $T/$1$i.png; sleep 0.3; done; }
t=$($U wlr-randr | sed -n 's/^ *Transform: //p'); [ $(date +%-S) -lt 35 ] || sleep $((61-$(date +%-S)))   # one minute for all of it
R --transform $t; sleep 1; shots full
$U gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.Notify test 0 "" "Test" "one-screen drawing check" "[]" "{}" 3000 >/dev/null
sleep 1.5; $U grim -s 0.5 $T/note.png; sleep 6; shots after
echo "different pictures after a full redraw: $(sha256sum $T/full*.png | cut -c1-64 | sort -u | wc -l), after a notification: $(sha256sum $T/after*.png | cut -c1-64 | sort -u | wc -l)"
cmp -s $T/full6.png $T/after6.png && echo "REDRAW_OK: the same as before the notification" || echo "DIFFERENT: look at $T (full6, note, after6), it may be the clock, a cursor, the app, or the lock screen, where the notification stays"
