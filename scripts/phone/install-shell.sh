#!/bin/bash
# On the phone as root, from the folder build.sh made (out/shell): the two-screen shell, or back to what was there before.
# RESTARTS THE SHELL: open apps close. Needs the port's adaptation package and Droidian 102.
#   install-shell.sh            install
#   install-shell.sh --restore  every file back to how it was before the first install
set -e; N=$(cd "$(dirname "$0")" && pwd); K=/var/lib/surface-duo-one/before
[ -z "$1" ] || [ "$1" = --restore ] || { echo "unknown option $1"; exit 1; }
! mmcli -m any --voice-list-calls 2>/dev/null | grep -qE "active|ringing|dialing|held" || { echo "CALL_ACTIVE: not now"; exit 1; }
version() { dpkg-query -W -f='${Version}' "$1"; }
keep() { # the file as it was before the first install, or a note that there was none
    [ -e "$K$1" ] || [ -e "$K$1.none" ] || { mkdir -p "$K$(dirname "$1")"; if [ -e "$1" ]; then cp -p "$1" "$K$1"; else touch "$K$1.none"; fi; }; }
G=/home/droidian/.config/gtk-4.0/gtk.css; G4=/usr/share/sfduo/gtk4.css; SC=/usr/share/glib-2.0/schemas   # touch sizes for GTK 4 apps
put() { keep "$3"; mkdir -p "$(dirname "$3")"; install -m"$1" "$N/$2" "$3.new"; mv "$3.new" "$3"; }
if [ "$1" = --restore ]; then
    [ -d $K ] || { echo NOTHING_TO_RESTORE; exit 1; }
    (cd $K; find . -type f | sed 's/^\.//; s/\.none$//') | while IFS= read -r f; do
        if [ -e "$K$f.none" ]; then rm -f "$f"; else cp -p "$K$f" "$f.new"; mv "$f.new" "$f"; fi; done
    [ "$(readlink $G)" != $G4 ] || unlink $G   # only our link, never a file of the user's own
    mv $K $K.$(date +%s)
else
    (cd "$N" && sha256sum -c --quiet SHA256SUMS)
    for c in sfduo-phoc-install sfduo-phosh-install sfduo-osk-install sfduo-shell-css glib-compile-schemas wlr-randr binder-call; do command -v $c >/dev/null || { echo "MISSING $c"; exit 1; }; done
    # built for exactly these
    for x in phoc=7e682c6 phosh=bee1861 phosh-osk-stevia=cfcbe7a callaudiod=65b1bbd; do v=$(version ${x%=*}); case "$v" in *.${x#*=}.*) ;; *) echo "VERSION_MISMATCH ${x%=*} $v"; exit 1;; esac; done
    P=/usr/lib/sfduo
    # the port's script puts this one in place; left behind, the packaged phosh shows a black shade
    keep /var/lib/droidian/phosh-notch/qcom,sm8150-mtp.json
    for m in phoc phosh osk; do keep /etc/sfduo/$m-stock; rm -f /etc/sfduo/$m-stock; done
    put 755 phoc "$P/phoc/$(version phoc)/phoc"
    put 755 phosh "$P/phosh/$(version phosh)/phosh"
    put 755 keyboard "$P/osk/phosh-osk-stevia/$(version phosh-osk-stevia)/phosh-osk-stevia"
    put 644 qcom,sm8150-mtp.json "$P/phosh/display-panels/qcom,sm8150-mtp.json"
    put 644 gtk.css.in /usr/share/sfduo/gtk.css.in
    put 644 gtk4.css $G4
    put 644 61_surface-duo-one-touch.gschema.override $SC/61_surface-duo-one-touch.gschema.override
    # GTK 4 reads a style sheet only from the user's folder; one that is already there stays
    [ -d ${G%/*} ] || install -d -m700 -o droidian -g droidian ${G%/*}
    [ -e $G ] || [ -L $G ] || { ln -s $G4 $G; chown -h droidian:droidian $G; }
    put 755 callaudiod /usr/bin/callaudiod
    for f in sfduo-posture sfduo-one-panel sfduo-fingerprint; do put 755 $f /usr/local/bin/$f; done
    put 644 sfduo-one-panel.desktop /etc/xdg/autostart/sfduo-one-panel.desktop
fi
glib-compile-schemas $SC
pkill -x callaudiod || true   # started again on demand
# the port's own scripts put its programs in place, or the packaged ones: where there is no build, or where the marker of
# an earlier --restore of theirs says to keep the packaged one
a() { # SCRIPT BUILD MARKER
    if [ -e "$3" ]; then $1 --restore
    elif [ -e "$2" ]; then $1 --patched
    else $1 --restore || true; rm -f "$3"; fi; }
P=/usr/lib/sfduo; M=/etc/sfduo
a sfduo-phoc-install "$P/phoc/$(version phoc)/phoc" $M/phoc-stock
a sfduo-phosh-install "$P/phosh/$(version phosh)/phosh" $M/phosh-stock
a sfduo-osk-install "$P/osk/phosh-osk-stevia/$(version phosh-osk-stevia)/phosh-osk-stevia" $M/osk-stock
sfduo-shell-css
# not "restart": started while the old session is still ending, the new one aborts and is started a second time
systemctl stop phosh
for i in $(seq 60); do case "$(systemctl --user -M droidian@ is-active gnome-session-manager@phosh.service || true)" in *activ*ing) ;; active) ;; *) break;; esac; sleep 0.25; done
systemctl reset-failed phosh 2>/dev/null || true; systemctl start phosh
up() { pgrep -x phosh >/dev/null && pgrep -x phoc >/dev/null && pgrep -f phosh-osk-stevia >/dev/null; }
for i in $(seq 40); do sleep 1; ! up || break; done; sleep 5
up || { echo "SHELL_NOT_UP: undo with  $0 --restore"; exit 1; }
[ "$1" = --restore ] && echo SHELL_RESTORED || echo SHELL_INSTALLED
