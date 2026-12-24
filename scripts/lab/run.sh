#!/bin/bash
# run.sh ROOTFS.img LAB...: the built shell without a phone, at the Duo's size, after build.sh. On the same machine, as root.
# LAB is a name in this folder (turns, move-button, ...). Pictures and logs: work/lab/<LAB>/shots.
# It shows layout and behavior, not the phone's own drawing: another renderer, no real panels (docs/FINDINGS.md).
#   PHOSH_ARGS=   starts locked (default -U, unlocked)      LAB_SOUND=1  a sound server without hardware
#   LAB_PHOC=FILE  another phoc, such as the one for upright app cards (docs/BUILDING.md)
#   LAB_ENV="A=b" exported to the lab                       LAB_OPT=DIR  seen as /opt/<name of DIR>
set -eo pipefail
[ "$(id -u)" = 0 ] && [ -f "$1" ] && [ -n "$2" ] || { sed -n '2,9p' "$0"; exit 1; }
H=$(cd "$(dirname "$0")" && pwd); T=$(cd "$H/../.." && pwd); I=$(realpath "$1"); shift
W=${WORK:-$T/work}; OUT=${OUT:-$T/out}; S=$OUT/shell; P=$W/src/port/adaptation/shell
if [ $# -gt 1 ]; then for n in "$@"; do echo "#### $n"; bash "$H/run.sh" "$I" "$n"; done; exit; fi
N=$1; [ -f "$H/$N.sh" ] && [ -d "$W/upper" ] && [ -f "$S/phoc" ] || { echo "no lab $N, or nothing built yet"; exit 1; }
B=$W/lab/$N; L=$B/image; R=$B/root; O=$B/shots
clean() { umount -R "$R" 2>/dev/null || umount -Rl "$R" 2>/dev/null || true; umount "$L" 2>/dev/null || true; }
trap clean EXIT; clean; rm -rf "$B/u" "$B/w" "$O"; mkdir -p "$L" "$R" "$O" "$B/u" "$B/w"
mount -o loop,ro,noload "$I" "$L"
mount -t overlay overlay -o "lowerdir=$W/upper:$L,upperdir=$B/u,workdir=$B/w" "$R"
# private: a mount inside a shared copy of /dev shows up in the real one
for d in dev dev/pts sys; do mount --bind /$d $R/$d; mount --make-private $R/$d; done; mount -t tmpfs tmpfs $R/dev/shm; mount -t tmpfs tmpfs $R/run; mount -t tmpfs tmpfs $R/tmp; chmod 1777 $R/tmp $R/dev/shm
# nodes of our own: the group that owns the real ones has another number in the image
mount -t tmpfs tmpfs $R/dev/dri; mknod -m 666 $R/dev/dri/card0 c 226 0; mknod -m 666 $R/dev/dri/renderD128 c 226 128
install -m755 "${LAB_PHOC:-$S/phoc}" $R/usr/bin/phoc; install -m755 "$S/phosh" $R/usr/libexec/phosh; install -m755 "$S/keyboard" $R/usr/bin/phosh-osk-stevia
mkdir -p $R/root/lab; chmod 755 $R/root $R/root/lab; install -m755 "$S/sfduo-one-panel" "$H/drag.py" $R/root/lab/
mkdir -p $R/var/lib/droidian/phosh-notch $R/run/user/32011 $R/tmp/shots; cp "$S/qcom,sm8150-mtp.json" $R/var/lib/droidian/phosh-notch/
chown -R 32011:32011 $R/run/user/32011 $R/tmp/shots; chmod 700 $R/run/user/32011
{ sed -n '/^\[output:HWCOMPOSER-1\]/,/^\[output:Virtual-1\]/p' $P/phoc.ini | sed '$d; s/HWCOMPOSER-1/HEADLESS-1/'; echo 'mode = 2784x1800'; } > $R/tmp/phoc.ini; cat $R/tmp/phoc.ini | grep -v '^#'
mkdir -p $R/etc/phosh; cp $P/phoc.ini $R/etc/phosh/phoc.ini; mkdir -p $R/home/droidian/.config/gtk-3.0; python3 $P/sfduo-shell-css --scale 2 --template "$S/gtk.css.in" -o $R/home/droidian/.config/gtk-3.0/gtk.css; chown -R 32011:32011 $R/home/droidian
[ -z "$LAB_OPT" ] || { mkdir -p $R/opt/${LAB_OPT##*/}; mount --bind $LAB_OPT $R/opt/${LAB_OPT##*/}; } # an unpacked app, seen as /opt/<name>
{ ! grep -q "^# needs: lib" "$H/$N.sh" || cat "$H/lib.sh"; cat "$H/$N.sh"; } > $R/tmp/lab.sh
echo "${PHOSH_ARGS--U}" > $R/tmp/phosh-args
echo "${LAB_ENV:+export $LAB_ENV}" > $R/tmp/lab-env # e.g. LAB_ENV=MALLOC_PERTURB_=165: freed memory is overwritten
[ -z "$LAB_SOUND" ] || cat >> $R/tmp/lab-env <<'G' # a sound server without hardware, up before the shell; libpulse's own retries on the system bus are slow
export PULSE_SERVER=unix:/tmp/pulse.sock
DBUS_SYSTEM_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS pulseaudio -n --daemonize=no --exit-idle-time=-1 -L "module-native-protocol-unix socket=/tmp/pulse.sock auth-anonymous=1" -L "module-null-sink sink_name=out" -L module-null-source > /tmp/pulse.log 2>&1 &
for i in $(seq 80); do pactl info >/dev/null 2>&1 && break; sleep 0.25; done
G
cat > $R/tmp/run.sh <<'G'
export HOME=/home/droidian XDG_RUNTIME_DIR=/run/user/32011 XDG_CURRENT_DESKTOP=Phosh:GNOME XDG_SESSION_TYPE=wayland LANG=C.UTF-8
export WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 LIBGL_ALWAYS_SOFTWARE=1 PHOSH_DEBUG=fake-builtin GMOBILE_DT_COMPATIBLES=qcom,sm8150-mtp
export G_RESOURCE_OVERLAYS=/org/gnome/gmobile/devices/display-panels=/var/lib/droidian/phosh-notch
cd $HOME; phoc -S -C /tmp/phoc.ini -E /tmp/session.sh > /tmp/phoc.log 2>&1 & P=$!
for i in $(seq 560); do [ -e /tmp/done ] && break; kill -0 $P 2>/dev/null || break; sleep 0.5; done
kill $P 2>/dev/null; echo "phoc log:"; grep -iE "error|fail|crit" /tmp/phoc.log | tail -15
G
cat > $R/tmp/session.sh <<'G'
#!/bin/bash
. /tmp/lab-env
/usr/libexec/phosh $(cat /tmp/phosh-args) > /tmp/phosh.log 2>&1 &
phosh-osk-stevia > /tmp/osk.log 2>&1 &
bash /tmp/lab.sh > /tmp/lab.log 2>&1; touch /tmp/done
G
chmod 755 $R/tmp/*.sh
unshare -p -u -f --kill-child -m bash -c "hostname surface-duo; mount -t proc proc $R/proc; exec chroot $R runuser -u droidian -- env -u XDG_RUNTIME_DIR XDG_RUNTIME_DIR=/run/user/32011 dbus-run-session bash /tmp/run.sh" > "$B/run.log" 2>&1 || true; sed -n "/^phoc log:/,\$p" "$B/run.log" | cut -c1-200
cat $R/tmp/lab.log 2>/dev/null; echo "phosh log:"; tail -12 $R/tmp/phosh.log 2>/dev/null | cut -c1-200
cp $R/tmp/shots/*.png $R/tmp/*.log "$O/" 2>/dev/null || true; ls "$O"; echo LAB_DONE
