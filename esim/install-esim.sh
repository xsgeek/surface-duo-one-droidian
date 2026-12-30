#!/bin/bash
# On the phone as root, from the directory with the files: the command sfduo-esim, to use the Duo's built-in eSIM.
#   install-esim.sh            install; also gets lpac and qmicli from Droidian's package sources
#   install-esim.sh check      is it there, and does the modem show an eSIM (changes nothing)
#   install-esim.sh --restore  remove the command; the plans on the eSIM stay
set -euo pipefail
S=$(cd "$(dirname "$0")" && pwd); B=/usr/local/sbin/sfduo-esim
[ "$(id -u)" = 0 ] || { echo "run it as root"; exit 1; }
case "${1:-install}" in
install)
  for u in ofono sfduo-modem ModemManager; do systemctl cat $u > /dev/null 2>&1 || { echo "this system has no $u: not installed"; exit 1; }; done
  if ! command -v lpac > /dev/null || ! command -v qmicli > /dev/null; then
    # Only adding is fine here: an upgrade or removal of something else is not ours to decide
    plan=$(apt-get install -s --no-install-recommends lpac libqmi-utils) || { echo "lpac and libqmi-utils cannot be installed. Try 'apt-get update' first"; exit 1; }
    if grep -qE '^Remv|^Inst [^ ]+ \[' <<< "$plan"; then grep -E '^Remv|^Inst [^ ]+ \[' <<< "$plan"; echo "this would change other packages: not installed"; exit 1; fi
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends lpac libqmi-utils
  fi
  install -m755 "$S/sfduo-esim" $B; echo INSTALLED;;
check)
  for c in $B lpac qmicli; do command -v $c || echo "$c: missing"; done
  timeout 20 qmicli -d qrtr://0 --uim-get-slot-status | grep -E 'Physical|Slot status|eUICC';;
--restore)
  [ "$($B status 2>/dev/null | head -1)" != "In use: the eSIM" ] || { echo "the eSIM is in use: first run 'sudo sfduo-esim use card'"; exit 1; }
  nmcli -t -f NAME connection | grep -xE 'eSIM [0-9]{4}' | while read -r c; do nmcli connection delete "$c" > /dev/null || true; done
  rm -f $B; rm -rf /var/lib/sfduo-esim; echo "RESTORED. The packages stay; to remove them: apt-get remove lpac libqmi-utils";;
*) sed -n '2,5p' "$0"; exit 1;;
esac
