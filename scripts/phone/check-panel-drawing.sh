#!/bin/bash
# On the phone as root, awake and unlocked: counts the new pictures that reach the right panel, whole and in one-panel
# mode (no fold needed; about 15 s; goes back to the whole display by itself). 0 changes with the keyboard shown = nothing is drawn.
U="runuser -u droidian -- env XDG_RUNTIME_DIR=/run/user/32011 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/32011/bus WAYLAND_DISPLAY=wayland-0"
[ "$(cat /sys/class/drm/card0-DSI-2/dpms)" = On ] || { echo SCREEN_OFF; exit 1; }
loginctl show-session $(loginctl --no-legend | awk '/seat0/{print $1;exit}') -p LockedHint
cat > /tmp/w.py <<'P'
import re,sys,time
f='/sys/kernel/debug/dri/0/crtc188/status'; t0=time.time(); last=None; seq=[]; n=0
while time.time()-t0<float(sys.argv[1]):
    s=open(f).read(); n+=1
    k=(re.findall(r'fb:(\d+)',s), re.findall(r'src_x:\s*(\d+)',s), re.findall(r'src_w:\s*(\d+)',s), re.findall(r'total_framecount:(\d+)',s))
    if k!=last: seq.append((round(time.time()-t0,2),)+tuple(''.join(x[:1]) for x in k)); last=k
    time.sleep(0.004)
print(n,'reads',len(seq)-1,'changes', seq[:4],'...',seq[-4:])
P
W="python3 /tmp/w.py"
echo idle; $W 2
$U wlr-randr >/dev/null
systemd-run -q --collect --on-active=20 --timer-property=AccuracySec=100ms $U wlr-randr --output HWCOMPOSER-1 --custom-mode 2784x1800@60
echo "control: keyboard shown"; $W 2.5 & sleep 0.3; $U gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method sm.puri.OSK0.SetVisible true; wait; $U gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method sm.puri.OSK0.SetVisible false; sleep 1
echo "to one panel"; $W 4 & sleep 0.3; $U wlr-randr --output HWCOMPOSER-1 --custom-mode 1350x1800@60; wait
echo "in one panel: keyboard shown"; $W 2.5 & sleep 0.3; $U gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method sm.puri.OSK0.SetVisible true; wait; $U gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method sm.puri.OSK0.SetVisible false
echo "back"; $W 3 & sleep 0.3; $U wlr-randr --output HWCOMPOSER-1 --custom-mode 2784x1800@60; wait
journalctl --no-pager -o cat --since "-20s" _PID=$(pgrep -x phoc) | tail -8
