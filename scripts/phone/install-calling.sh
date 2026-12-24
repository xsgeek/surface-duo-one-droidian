#!/bin/bash
# On the phone as root, from the folder build.sh made (out/calling): what calls over LTE needed on our phone, or back.
# Needs the port's adaptation package and Droidian 102. Changes nothing until the phone is restarted. See calling/README.md.
#   install-calling.sh            install
#   install-calling.sh --restore  every file back to how it was before the first install
set -e; N=$(cd "$(dirname "$0")" && pwd); K=/var/lib/surface-duo-one/before-calling; U=/etc/systemd/system
PLUGIN=/usr/lib/aarch64-linux-gnu/ofono/plugins/qtibinderpluginext.so
UNITS="sfduo-ims-data.service sfduo-ims-rtp.service sfduo-modem-online.service sfduo-data-up.service sfduo-ofono-watchdog.timer"
[ -z "$1" ] || [ "$1" = --restore ] || { echo "unknown option $1"; exit 1; }
! timeout 10 mmcli -m any --voice-list-calls 2>/dev/null | grep -qE "active|ringing|dialing|held" || { echo "CALL_ACTIVE: not now"; exit 1; }
keep() { [ -e "$K$1" ] || [ -e "$K$1.none" ] || { mkdir -p "$K$(dirname "$1")"; if [ -e "$1" ]; then cp -p "$1" "$K$1"; else touch "$K$1.none"; fi; }; }
put() { keep "$3"; mkdir -p "$(dirname "$3")"; install -m"$1" "$N/$2" "$3.new"; mv "$3.new" "$3"; }
if [ "$1" = --restore ]; then
    [ -d $K ] || { echo NOTHING_TO_RESTORE; exit 1; }
    for u in $UNITS; do [ ! -e "$K$U/$u.none" ] || systemctl disable $u 2>/dev/null || true; done
    (cd $K; find . -type f | sed 's/^\.//; s/\.none$//') | while IFS= read -r f; do
        if [ -e "$K$f.none" ]; then rm -f "$f"; else cp -p "$K$f" "$f.new"; mv "$f.new" "$f"; fi; done
    mv $K $K.$(date +%s); systemctl daemon-reload 2>/dev/null || true
    echo "CALLING_RESTORED: restart the phone"; exit 0
fi
(cd "$N" && sha256sum -c --quiet SHA256SUMS)
for c in lxc-info getprop busctl nmcli python3 ofonod sfduo-modem; do command -v $c >/dev/null || [ -x /usr/sbin/$c ] || [ -x /usr/local/sbin/$c ] || { echo "MISSING $c"; exit 1; }; done
! ldd "$N/qtibinderpluginext.so" | grep "not found" || { echo "LIBRARIES_MISSING: the plugin does not fit this system"; exit 1; }
put 644 qtibinderpluginext.so $PLUGIN
put 644 qti.conf /etc/ofono/binder.d/qti.conf
for f in sfduo-ims-daemon sfduo-ofono-watchdog sfduo-modem-online sfduo-data-up; do put 755 $f /usr/local/sbin/$f; done
for u in $UNITS sfduo-ofono-watchdog.service; do put 644 $u $U/$u; done
put 644 ModemManager-90-sfduo-order.conf $U/ModemManager.service.d/90-sfduo-order.conf
systemctl daemon-reload 2>/dev/null || true
systemctl enable $UNITS
echo "CALLING_INSTALLED: restart the phone, then see calling/README.md for how to check"
