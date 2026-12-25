#!/bin/bash
# On the phone as root, from the directory with the files: a restart or power-off that does not get stuck when the screen is off.
#   install-shutdown.sh            install; works from the next restart on, nothing is restarted now
#   install-shutdown.sh check      is it there, and what it did at the last shutdowns
#   install-shutdown.sh --restore  remove it
set -euo pipefail
S=$(cd "$(dirname "$0")" && pwd); U=/etc/systemd/system; B=/usr/local/sbin/sfduo-fast-shutdown; P=/sys/module/rcutree/parameters
N="sfduo-fast-shutdown.service sfduo-fast-shutdown-late.service"
[ "$(id -u)" = 0 ] || { echo "run it as root"; exit 1; }
case "${1:-install}" in
install)
  command -v mobile-power-saver > /dev/null || { echo "mobile-power-saver is not on this system: nothing to fix"; exit 1; }
  for f in $P/jiffies_till_first_fqs $P/jiffies_till_next_fqs /sys/kernel/rcu_normal /sys/kernel/rcu_expedited; do [ -e $f ] || { echo "this kernel has no $f: not installed"; exit 1; }; done
  install -m755 "$S/sfduo-fast-shutdown" $B; for n in $N; do install -m644 "$S/$n" $U/$n; done
  systemctl daemon-reload; for n in $N; do systemd-analyze verify $U/$n; done
  systemctl enable --now $N; for n in $N; do systemctl is-active --quiet $n; done; echo INSTALLED;;
check)
  for n in $N; do echo "$n: $(systemctl is-enabled $n 2>/dev/null || true) $(systemctl is-active $n || true)"; done
  journalctl --no-pager -o short-iso -t sfduo-fast-shutdown | tail -6;;
--restore)
  systemctl disable $N; for n in $N; do rm -f $U/$n; done; rm -f $B; systemctl daemon-reload; echo RESTORED;;
*) sed -n '2,5p' "$0"; exit 1;;
esac
