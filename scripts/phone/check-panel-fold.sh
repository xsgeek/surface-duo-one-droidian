#!/bin/bash
# On the phone as root, open and awake, about 30 s: goes through what folding does, without a fold, and says
# - whether the pictures drawn for one panel show anything (a screenshot right after going back reads one of them)
# - how long switching the left panel takes, also after sleeping (more than 2 s = the display service stands still)
U="runuser -u droidian -- env XDG_RUNTIME_DIR=/run/user/32011 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/32011/bus WAYLAND_DISPLAY=wayland-0"
S="binder-call -d /dev/hwbinder vendor.surface.displaytopology@1.0::IDisplayTopology/default"
D() { $U gdbus call --timeout 20 --session --dest $1 --object-path $2 --method $3 "${@:4}" >/dev/null; }
sleep_() { D org.gnome.Mutter.DisplayConfig /org/gnome/Mutter/DisplayConfig org.freedesktop.DBus.Properties.Set org.gnome.Mutter.DisplayConfig PowerSaveMode "<int32 $1>"; }
key() { D sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0.SetVisible $1; }
now() { date +%s%3N; }; p() { echo "$(cat /sys/class/drm/card0-DSI-1/dpms)/$(cat /sys/class/drm/card0-DSI-2/dpms)"; }
sw() { t=$(now); timeout 20 $S 1 $1 reply i32 >/dev/null; q=$(($(now)-t)); sleep 0.5; echo "$2: $q ms, left/right $(p)"; }
mode() { timeout 20 $U wlr-randr --output HWCOMPOSER-1 --custom-mode $1x1800@60; }
[ "$(p)" = On/On ] || { echo "SCREEN_OFF: wake it first"; exit 1; }
end() { timeout 20 $S 1 2 reply i32 >/dev/null; mode 2784; }; trap end EXIT
mode 1350; sw 1 "left off"; key true; sleep 1; key false; sleep 0.7; key true; sleep 1
sleep_ 3; sleep 1.5; echo "asleep: $(p)"; sleep_ 0; sleep 1; echo "woken: $(p)"; sw 1 "left off after waking"; key false; sleep 0.5; key true; sleep 1.2
sw 2 "left on"; $U sh -c 'wlr-randr --output HWCOMPOSER-1 --custom-mode 2784x1800@60; grim -s 0.25 /tmp/fold.png'; key false
echo "picture of one panel: $(stat -c %s /tmp/fold.png) bytes (all black is about 890)"
