# settle NAME: screenshot once the picture has changed from the last shot and then stopped changing (max 20 s)
LAST=none
settle() { local p=x c n=0 i; for i in $(seq 40); do sleep 0.5; grim -s 1 /tmp/shots/.s.png 2>/dev/null || continue; c=$(md5sum < /tmp/shots/.s.png)
  if [ "$c" = "$p" ] && [ "$c" != "$LAST" ]; then n=$((n+1)); else n=0; fi; p=$c; [ $n -ge 2 ] && break; done
  LAST=$c; mv /tmp/shots/.s.png /tmp/shots/$1.png && echo "shot $1 after $i polls"; }
export GDK_BACKEND=wayland; exec 3>&2 2>/tmp/apps.log
settle home
kgx & settle console-osk; pkill kgx; settle home2
gdbus call --session -d org.freedesktop.Notifications -o /org/freedesktop/Notifications -m org.freedesktop.Notifications.Notify Test 0 chat-symbolic "Test message" "A notification banner" '[]' '{}' 4000 >/dev/null; settle banner
gnome-text-editor & settle editor
wtype -M ctrl -k comma -m ctrl; settle editor-prefs; wtype -k Escape; settle editor2
wtype -k F11; settle fullscreen; wtype -k F11; settle editor3; pkill -f gnome-text-editor; settle home3
gnome-calls -p dummy & settle calls-dummy; kill -USR1 $(pgrep -f "gnome-calls -p" | head -1); settle incoming-call; wlr-randr >/dev/null; pkill gnome-calls; settle home4
gnome-calculator & settle calc; wlr-randr --output HEADLESS-1 --transform 90; settle portrait; kgx & settle portrait-osk
