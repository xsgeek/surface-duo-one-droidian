# The keyboard's speech button end to end, with the fake recogniser and a silent microphone.
# LAB_OPT = a folder with osk, sfduo-speech; LAB_SOUND=1; LAB_ENV="D=/opt/<folder>"
# With CLIPS=<folder of wav and txt> and DATA=<recogniser data> in LAB_ENV: the real Vosk, hearing those clips instead.
O=HEADLESS-1
# settle NAME: screenshot once the picture has changed from the last shot and then stopped changing (max 12 s)
LAST=none
settle() { local p=x c n=0 i; for i in $(seq 24); do sleep 0.5; grim -s 1 /tmp/shots/.s.png 2>/dev/null || continue; c=$(md5sum < /tmp/shots/.s.png)
  [ $(stat -c %s /tmp/shots/.s.png) -lt 9000 ] && { n=0; p=x; continue; } # blank: fading or turning
  if [ "$c" = "$p" ] && [ "$c" != "$LAST" ]; then n=$((n+1)); else n=0; fi; p=$c; [ $n -ge 2 ] && break; done
  pgrep -x phosh >/dev/null || echo "SHELL_DEAD at $1"; LAST=$c; mv /tmp/shots/.s.png /tmp/shots/$1.png && echo "shot $1 after $i polls"; }
kb() { gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method sm.puri.OSK0.SetVisible $1 >/dev/null 2>&1 || echo "SetVisible FAILED"; }
mic() { echo "$1: microphone streams: $(pactl list short source-outputs | wc -l), recogniser: $(pgrep -fc -- --recogniser)"; }
waitfor() { local i; for i in $(seq 60); do eval "$1" && return; sleep 0.25; done; echo "TIMEOUT: $1"; }
cat > /tmp/a11y.py <<'P'
import sys, time, gi
gi.require_version("Atspi", "2.0")
from gi.repository import Atspi
def walk(n):
    if n is None: return
    yield n
    for i in range(min(n.get_child_count(), 200)): yield from walk(n.get_child_at_index(i))
Atspi.init(); what = sys.argv[1]
for _ in range(12):
    d = Atspi.get_desktop(0); apps = [d.get_child_at_index(i) for i in range(d.get_child_count())]
    for app in apps:
        if app is None: continue
        for n in walk(app):
            role = n.get_role_name()
            if what in ("mic", "press") and app.get_name() in ("osk", "phosh-osk-stevia") and role == "toggle button":
                vis = n.get_state_set().contains(Atspi.StateType.SHOWING)
                if what == "mic": print("button showing:", vis); sys.exit()
                if vis: print("pressed:", n.do_action(0)); sys.exit()
            if what == "text" and "editor" in app.get_name().lower() and role in ("text", "entry") and n.get_state_set().contains(Atspi.StateType.SHOWING):
                print("text in the editor:", repr(Atspi.Text.get_text(n, 0, -1))); sys.exit()
    time.sleep(.3)
print("NOT FOUND", what, [a.get_name() for a in apps if a])
P
gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
waitfor 'pgrep -f ^phosh-osk-stevia >/dev/null'; pkill -f '^phosh-osk-stevia'; waitfor 'gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus --method org.freedesktop.DBus.NameHasOwner sm.puri.OSK0 | grep -q false'
wlr-randr --output $O --transform 270
${TRACE:+env WAYLAND_DEBUG=client} env G_MESSAGES_DEBUG=pos-speech-input $D/osk > /tmp/kb.log 2>&1 & K=$!
waitfor 'gdbus introspect --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 >/dev/null 2>&1'
rm -rf /home/droidian/.local/share/org.gnome.TextEditor # or it opens the last run's draft
${TRACE:+env WAYLAND_DEBUG=client} gnome-text-editor > /tmp/app.log 2>&1 &
settle 0-no-service >/dev/null; kb true; settle 0-no-service; echo "without the service: $(python3 /tmp/a11y.py mic)"
SFDUO_SPEECH_ENGINE=$([ -n "$CLIPS" ] && echo vosk || echo fake) SFDUO_SPEECH_DATA=$DATA SFDUO_SPEECH_IDLE=3 python3 $D/sfduo-speech > /tmp/srv.log 2>&1 & S=$!
waitfor '(exec 3<>/dev/tcp/127.0.0.1/2700) 2>/dev/null'; kb false; sleep 1; kb true; settle 1-ready; echo "with the service: $(python3 /tmp/a11y.py mic)"; mic before
new() { tail -n +$((N0+1)) /tmp/kb.log; } # only this dictation's lines
if [ -n "$CLIPS" ]; then
  pactl load-module module-null-sink sink_name=voice >/dev/null; pactl set-default-source voice.monitor
  for c in $CLIPS/*.wav; do N0=$(wc -l < /tmp/kb.log); python3 /tmp/a11y.py press >/dev/null; waitfor '[ "$(pactl list short source-outputs | wc -l)" = 1 ]'
    paplay --device=voice $c; python3 /tmp/a11y.py press >/dev/null; waitfor '[ "$(pactl list short source-outputs | wc -l)" = 0 ]'; waitfor "new | grep -q 'Final: '"
    echo "said:  $(cat ${c%.wav}.txt)"; new | sed -n 's/.*Final: /final: /p'; done
  sleep 1; python3 /tmp/a11y.py text; mic after; settle 2-real 8
else
for n in 1 2 3 4; do N0=$(wc -l < /tmp/kb.log); python3 /tmp/a11y.py press; waitfor "new | grep -q 'Partial: this is a$'"; mic "dictating $n"; [ $n = 1 ] && grim -s 1 /tmp/shots/2-dictating.png
  python3 /tmp/a11y.py press; waitfor "new | grep -q 'Final: '"; sleep 0.5; mic "stopped $n"; python3 /tmp/a11y.py text; done; fi
settle 3-stopped 8
python3 /tmp/a11y.py press; sleep 1; mic "third, dictating"; kb false; sleep 2; mic "keyboard hidden while dictating"; kb true; sleep 1
kill $S; sleep 1; settle 4-service-gone 8; echo "service stopped: $(python3 /tmp/a11y.py mic)"
kill -0 $K 2>/dev/null && echo KEYBOARD_ALIVE || echo KEYBOARD_DEAD; grep -iE 'critical|warning' /tmp/kb.log | sed 's/[0-9:.]* *//' | sort | uniq -c | head; echo "service log:"; cat /tmp/srv.log
[ -z "$TRACE" ] || { echo "keyboard trace:"; grep -E 'zwp_input_method_v2|Partial|Final|Enabling' /tmp/kb.log | grep -vE 'get_input_popup|grab_key' | cut -c1-150 | uniq | head -90; echo "editor trace:"; grep -E 'text_input_v3' /tmp/app.log | cut -c1-150 | head -90; }
