# settle NAME: screenshot once the picture has changed from the last shot and then stopped changing (max 12 s)
LAST=none
settle() { local p=x c n=0 i; for i in $(seq 24); do sleep 0.5; grim -s 1 /tmp/shots/.s.png 2>/dev/null || continue; c=$(md5sum < /tmp/shots/.s.png)
  [ $(stat -c %s /tmp/shots/.s.png) -lt 9000 ] && { n=0; p=x; continue; } # blank: fading or turning
  if [ "$c" = "$p" ] && [ "$c" != "$LAST" ]; then n=$((n+1)); else n=0; fi; p=$c; [ $n -ge 2 ] && break; done
  pgrep -x phosh >/dev/null || echo "SHELL_DEAD at $1"; LAST=$c; mv /tmp/shots/.s.png /tmp/shots/$1.png && echo "shot $1 after $i polls"; }
export GDK_BACKEND=wayland; exec 2>&1; settle start
owner() { gdbus call --session --dest org.freedesktop.DBus --object-path / --method org.freedesktop.DBus.GetConnectionUnixProcessID org.gnome.Calls 2>/dev/null | tr -dc '0-9 ' | awk '{print $NF}'; }
until_() { for i in $(seq 80); do "$@" && return 0; sleep 0.25; done; return 1; }
calls() { gdbus call --session --dest org.gnome.Calls --object-path /org/gnome/Calls --method org.freedesktop.DBus.ObjectManager.GetManagedObjects; }
have() { calls 2>/dev/null | grep -q "/org/gnome/Calls/Call"; }
gnome-calls -p dummy > /tmp/calls.log 2>&1 &
until_ test -n "$(owner)"; settle calls-window; P=$(owner); P=${P#32}; echo "owner: $(owner) procs:"; ps -eo pid,args | grep "[g]nome-calls"
for p in $(pgrep -x gnome-calls); do grep -i sigcgt /proc/$p/status | sed "s/^/pid $p /"; done
pkill -USR1 -x gnome-calls; until_ have && echo "CALL_RINGING" || echo "NO_CALL"; calls | cut -c1-400; ps -eo pid,args | grep "[g]nome-calls"; echo "calls log:"; tail -8 /tmp/calls.log
settle incoming; wlr-randr --output HEADLESS-1 --transform 90; settle incoming-p90; wlr-randr --output HEADLESS-1 --transform normal; settle incoming-back
gdbus call --session --dest org.gnome.Calls --object-path /org/gnome/Calls/Call/1 --method org.gnome.Calls.Call.Accept; settle active; wlr-randr --output HEADLESS-1 --transform 90; settle active-p90
