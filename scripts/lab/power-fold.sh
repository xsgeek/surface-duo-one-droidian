# Power button hit while folding: ignored while the hinge turns and for a second after, works otherwise.
O=HEADLESS-1; export SFDUO_OUTPUT=$O SFDUO_BACKLIGHT=/tmp/light
for p in 0 1; do mkdir -p /tmp/light/panel$p-backlight; echo 90 | tee /tmp/light/panel$p-backlight/{brightness,actual_brightness} >/dev/null; done
cat > /tmp/hinge.py <<'P'
# org.sfduo.Posture with the angle written to /tmp/angle
from gi.repository import Gio, GLib
X='<node><interface name="org.sfduo.Posture"><property name="Raw" type="u" access="read"/><property name="Posture" type="s" access="read"/></interface></node>'
s={"a":180}
name=lambda a: "folded" if a>220 else "flat" if 150<=a<=210 else "closed" if a<=10 else "between"
b=Gio.bus_get_sync(Gio.BusType.SESSION,None)
val=lambda k: GLib.Variant("u",s["a"]) if k=="Raw" else GLib.Variant("s",name(s["a"]))
b.register_object("/org/sfduo/Posture",Gio.DBusNodeInfo.new_for_xml(X).interfaces[0],None,lambda c,d,p,i,k:val(k),None)
Gio.bus_own_name_on_connection(b,"org.sfduo.Posture",0,None,None)
def still():
    b.emit_signal(None,"/org/sfduo/Posture","org.freedesktop.DBus.Properties","PropertiesChanged",GLib.Variant("(sa{sv}as)",("org.sfduo.Posture",{"Moving":GLib.Variant("b",False)},[])))
    return False
def tick():
    try: a=int(open("/tmp/angle").read())
    except (OSError,ValueError): return True
    if a!=s["a"]:
        old=name(s["a"]); s["a"]=a; d={"Raw":val("Raw")}
        if name(a)!=old: d["Posture"]=val("Posture")
        d["Moving"]=GLib.Variant("b",True); GLib.timeout_add(400,still)
        b.emit_signal(None,"/org/sfduo/Posture","org.freedesktop.DBus.Properties","PropertiesChanged",GLib.Variant("(sa{sv}as)",("org.sfduo.Posture",d,[])))
    return True
GLib.timeout_add(40,tick); GLib.MainLoop().run()
P
echo 180 > /tmp/angle; python3 /tmp/hinge.py > /tmp/hinge.log 2>&1 & H=$!
alive() { pgrep -x phosh >/dev/null || echo "SHELL_DEAD at $1"; pgrep -x phoc >/dev/null || echo "COMPOSITOR_DEAD at $1"; pgrep -f '^(/usr/bin/)?phosh-osk-stevia' >/dev/null || echo "KEYBOARD_DEAD at $1"; }
size() { wlr-randr | sed -n 's/^ *\([0-9]*x[0-9]*\) px.*current.*/\1/p; s/^ *Transform: /turned /p' | xargs; }
# turn N: through the shell, as its rotation does (0 upright, 1 90, 3 270)
cat > /tmp/turn.py <<'P'
import sys
from gi.repository import Gio, GLib
b=Gio.bus_get_sync(Gio.BusType.SESSION,None); N="org.gnome.Mutter.DisplayConfig"; P="/org/gnome/Mutter/DisplayConfig"
st=b.call_sync(N,P,N,"GetCurrentState",None,None,0,5000,None).unpack()
(conn,*_),modes,_p=st[1][0]; mode=next((m[0] for m in modes if m[6].get("is-current")),modes[0][0]); scale=st[2][0][2]
print("turn",sys.argv[1],"mode",mode,"of",[m[0] for m in modes])
b.call_sync(N,P,N,"ApplyMonitorsConfig",GLib.Variant("(uua(iiduba(ssa{sv}))a{sv})",(st[0],2,[(0,0,scale,int(sys.argv[1]),True,[(conn,mode,{})])],{})),None,0,5000,None)
P
turn() { python3 /tmp/turn.py $1 2>&1 | tail -1; sleep 0.5; }
# shot NAME: once the picture differs from the last one and has stopped changing
LAST=x; shot() { local p=x c n=0 i; sleep 3.5; for i in $(seq 20); do sleep 0.4; grim -s 1 /tmp/shots/.s.png 2>/dev/null || continue; c=$(md5sum < /tmp/shots/.s.png); [ $(stat -c %s /tmp/shots/.s.png) -lt 5000 ] && { n=0; p=x; continue; }
  [ "$c" = "$p" ] && [ "$c" != "$LAST" ] && n=$((n+1)) || n=0; p=$c; [ $n -ge 2 ] && break; done; [ "$c" != "$LAST" ] || echo "SAME PICTURE at $1"; LAST=$c; mv /tmp/shots/.s.png /tmp/shots/$1.png; alive $1
  echo "$1: $(python3 -c "import struct;print('%d x %d'%struct.unpack('>II',open('/tmp/shots/$1.png','rb').read(24)[16:]))"), hinge $(cat /tmp/angle), left light $(cat /tmp/light/panel0-backlight/brightness)"; }
fold() { echo $1 > /tmp/angle; local i w=$2; for i in $(seq 40); do [ "$(tail -1 /tmp/one.log | sed 's/.*panel: //')" = "$w" ] && return; sleep 0.1; done; echo "NO SWITCH at $1: $(tail -2 /tmp/one.log)"; }
kb() { gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method sm.puri.OSK0.SetVisible $1 >/dev/null; }
gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
for i in $(seq 60); do gdbus introspect --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 >/dev/null 2>&1 && break; sleep 0.25; done
python3 /root/lab/sfduo-one-panel > /tmp/one.log 2>&1 & D=$!
sleep 1; echo 220 > /tmp/angle; sleep 1; echo "at 220: $(cat /tmp/one.log)"; echo 180 > /tmp/angle
install -d /tmp/n 2>/dev/null
cat > /tmp/keys.py <<'P'
import gi,sys
gi.require_version("Gtk","4.0"); from gi.repository import Gtk,Gdk,GLib
full="full" in sys.argv
def act(a):
    w=Gtk.ApplicationWindow(application=a,title="keys"); l=Gtk.TextView(); l.get_buffer().set_text("TOP\n"+"\n".join("line %d"%i for i in range(60))); 
    b=Gtk.Box(orientation=1); l.set_vexpand(True); s=Gtk.Overlay(); sw=Gtk.ScrolledWindow(); sw.set_child(l); s.set_child(sw); e=Gtk.Label(label="BOTTOM EDGE",valign=Gtk.Align.END); s.add_overlay(e); w.set_child(s)
    k=Gtk.EventControllerKey(); k.set_propagation_phase(1); k.connect("key-pressed",lambda c,v,code,st:(print("KEY",Gdk.keyval_name(v),flush=True),False)[1]); w.add_controller(k)
    if full: w.fullscreen()
    w.present()
Gtk.Application(application_id="org.sfduo.Keys").run(None) if 0 else None
a=Gtk.Application(application_id="org.sfduo.Keys"); a.connect("activate",act); a.run(None)
P
# tap X Y W H (display size)
tap() { python3 /root/lab/drag.py $1 $2 $1 $2 $3 $4; sleep 0.4; }
bl() { tap 174 887 1392 900; }; bh() { tap 522 887 1392 900; }; bm() { tap 870 887 1392 900; }; bk() { tap 1218 887 1392 900; }
osk() { gdbus call --session --dest sm.puri.OSK0 --object-path /sm/puri/OSK0 --method org.freedesktop.DBus.Properties.Get sm.puri.OSK0 Visible; }
# one mouse stays plugged in, or the shell misses presses while it takes up a new one
{ sed '/^move(x1, y1)/,$d' /root/lab/drag.py; echo 'roundtrip(7); time.sleep(900)'; } > /tmp/hold.py; python3 /tmp/hold.py 0 0 0 0 1392 900 & sleep 0.5
act() { gdbus call --session --dest org.gnome.ScreenSaver --object-path /org/gnome/ScreenSaver --method org.gnome.ScreenSaver.GetActive; }
say() { sleep 1.5; echo "PB $1: asleep $(act)"; }
pb() { echo "press $(date +%T.%N | cut -c1-12)"; wtype -k XF86PowerOff; }
psm() { gdbus call --session --dest org.gnome.Mutter.DisplayConfig --object-path /org/gnome/Mutter/DisplayConfig --method org.freedesktop.DBus.Properties.Set org.gnome.Mutter.DisplayConfig PowerSaveMode "<int32 $1>" >/dev/null; }
wake() { psm 0; sleep 2; echo "   woken: asleep $(act)"; } # a made-up key does not wake the lab
sleep 2
pb; say "open, not folding (want true)"; wake
fold 358 "one panel"; pb; say "right after folding (want false)"; shot P1-folded-still-on
sleep 1; pb; say "folded, later (want true)"; wake
wtype -k Escape; echo 300 > /tmp/angle; sleep 0.2; pb; say "turning, before any switch (want false)"; sleep 1
fold 180 "both panels"; pb; say "right after opening (want false)"
sleep 1; pb; say "open, later (want true)"; wake
grep -iE 'power button' /tmp/phosh.log | tail -20
