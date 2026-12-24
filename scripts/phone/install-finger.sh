#!/bin/bash
# On the phone as root, from the directory with the fingerprint files: a finger for on-screen prompts and sudo.
#   install-finger.sh prompts    everything except sudo
#   install-finger.sh sudo       sudo too, once prompts have proved themselves
#   install-finger.sh check      what is installed, and whether the rules work
#   install-finger.sh --restore  every file back to how it was
# Keep a root SSH session (by key: it does not use these login files) open while running it.
set -eo pipefail
S=$(cd "$(dirname "$0")" && pwd); K=/root/finger-backup; M=/usr/lib/aarch64-linux-gnu/security/pam_sfduo_finger.so
LINE='-auth [success=done abort=die default=ignore] pam_sfduo_finger.so'
P1=/usr/share/polkit-1/actions/com.1password.1Password.policy
keep() { # the file as it was before the first install, or a note that there was none
  [ -e "$K$1" ] || [ -e "$K$1.none" ] || { mkdir -p "$K$(dirname "$1")"; if [ -e "$1" ]; then cp -p "$1" "$K$1"; else touch "$K$1.none"; fi; }; }
put() { keep "$2"; mkdir -p "$(dirname "$2")"; install -m"$3" "$1" "$2.sfduo-new"; mv "$2.sfduo-new" "$2"; echo "installed $2"; }
pam() { # $1 the login file, $2 where its content comes from
  { echo "$LINE"; grep -v pam_sfduo_finger "$2"; } > /run/sfduo-pam.new; [ "$(wc -l < /run/sfduo-pam.new)" -gt 3 ]; put /run/sfduo-pam.new "$1" 644; rm /run/sfduo-pam.new; }
running() { [ -d /run/systemd/system ]; }
bus() { ! running || busctl call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig; }
check() {
  [ -e $M ] && echo "module    present" || echo "module    absent"
  for f in /etc/pam.d/{polkit-1,sudo,sudo-i}; do [ ! -e $f ] && echo "absent    $f" || { grep -q pam_sfduo_finger $f 2>/dev/null && echo "finger    $f" || echo "no finger $f"; }; done
  running || return 0
  systemctl is-active sfduo-finger-admin.socket || true
  # Remove of a finger that does not exist: harmless whether it is refused by the bus (as it should be) or not
  local r; r=$(runuser -u droidian -- busctl --system call org.droidian.fingerprint /org/droidian/fingerprint org.droidian.fingerprint Remove s none 2>&1 || true)
  if [[ $r == *"Access denied"* ]]; then echo "RULE_OK: programs cannot change fingers"; else echo "RULE_MISSING: programs can change fingers ($r)"; return 1; fi; }
case "$1" in
prompts)
  (cd "$S" && sha256sum -c --quiet SHA256SUMS); python3 -c 'import ctypes, sys; ctypes.CDLL(sys.argv[1], 2).pam_sm_authenticate' "$S/pam_sfduo_finger.so"
  put "$S/sfduo-password" /etc/pam.d/sfduo-password 644
  put "$S/sfduo-finger-admin" /usr/local/libexec/sfduo-finger-admin 755
  put "$S/sfduo-finger-admin.socket" /etc/systemd/system/sfduo-finger-admin.socket 644
  put "$S/sfduo-finger-admin@.service" /etc/systemd/system/sfduo-finger-admin@.service 644
  put "$S/sfduo-fingers" /usr/local/bin/sfduo-fingers 755
  put "$S/com.xsgeek.sfduo.Fingers.desktop" /usr/local/share/applications/com.xsgeek.sfduo.Fingers.desktop 644
  put "$S/sfduo-fingerprint" /usr/local/bin/sfduo-fingerprint 755
  put "$S/sfduo-fingerprint.conf" /etc/dbus-1/system.d/sfduo-fingerprint.conf 644
  if [ -e $P1 ]; then sed -E 's#(policykit\.owner">)[^<]*#\1unix-user:droidian#' $P1 > /run/sfduo-policy.new; put /run/sfduo-policy.new $P1 644; rm /run/sfduo-policy.new; fi
  if running; then systemctl daemon-reload; systemctl enable --now sfduo-finger-admin.socket; else systemctl enable sfduo-finger-admin.socket; fi
  bus; sleep 1; check > /run/sfduo-check || { cat /run/sfduo-check; echo "not turning prompts on"; exit 1; }
  # last, and only with everything else in place: from here a finger counts
  put "$S/pam_sfduo_finger.so" $M 644; B=/etc/pam.d/polkit-1; [ -e $B ] || B=/usr/lib/pam.d/polkit-1; pam /etc/pam.d/polkit-1 $B
  check; echo "PROMPTS_OK (the buzz starts with the next restart of the shell)";;
sudo) [ -e $M ]; for f in sudo sudo-i; do pam /etc/pam.d/$f /etc/pam.d/$f; done; check; echo SUDO_OK;;
check) check;;
--restore)
  [ -d $K ]; running && systemctl disable --now sfduo-finger-admin.socket 2>/dev/null || systemctl disable sfduo-finger-admin.socket 2>/dev/null || true
  # the login files first, the module last
  for f in /etc/pam.d/{sudo,sudo-i,polkit-1} $(cd $K && find . -type f | sed 's/^\.//; s/\.none$//' | grep -vE "^/etc/pam.d/(sudo|sudo-i|polkit-1)$|^$M$") $M; do
    if [ -e "$K$f.none" ]; then rm -f "$f"; echo "removed  $f"; elif [ -e "$K$f" ]; then cp -p "$K$f" "$f.sfduo-new"; mv "$f.sfduo-new" "$f"; echo "restored $f"; fi; done
  ! running || systemctl daemon-reload; bus; mv $K $K.$(date +%s); echo RESTORED;;
*) sed -n '2,7p' "$0"; exit 1;;
esac
