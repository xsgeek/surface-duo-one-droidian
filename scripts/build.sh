#!/bin/bash
# build.sh ROOTFS.img: build everything against the phone's own libraries. On an arm64 Linux machine, as root.
# ROOTFS.img is an ext4 image of the phone's root file system with Droidian 102. It is only read: the build tools go in a
# layer over it, in WORK (default: work/), which is kept for the next build and for the labs.
# Result: OUT (default: out/), ready to copy to the phone. See docs/BUILDING.md.
set -eo pipefail
[ "$(id -u)" = 0 ] && [ -f "$1" ] || { sed -n '2,6p' "$0"; exit 1; }
[ "$(uname -m)" = aarch64 ] || { echo "needs an arm64 machine"; exit 1; }
T=$(cd "$(dirname "$0")/.." && pwd); I=$(realpath "$1"); W=${WORK:-$T/work}; OUT=${OUT:-$T/out}; L=$W/image; R=$W/root
clean() { umount -R "$R" 2>/dev/null || umount -Rl "$R" 2>/dev/null || true; umount "$L" 2>/dev/null || true; }
trap clean EXIT; clean; mkdir -p "$L" "$R" "$W/upper" "$W/tmp" "$OUT"
[ -d "$W/src/port" ] || { rm -rf "$W/src"; bash "$T/scripts/fetch.sh" "$W/src"; }
mount -o loop,ro,noload "$I" "$L"; mount -t overlay overlay -o "lowerdir=$L,upperdir=$W/upper,workdir=$W/tmp" "$R"
# private: unmounting a shared copy of /dev would take the build machine's own /dev/pts
for d in dev dev/pts proc; do mount --bind /$d "$R/$d"; mount --make-private "$R/$d"; done
mkdir -p "$R/root/src"; mount --bind "$W/src" "$R/root/src"
rm -f "$R/etc/resolv.conf"; cat /etc/resolv.conf > "$R/etc/resolv.conf"
printf '#!/bin/sh\nexit 101\n' > "$R/usr/sbin/policy-rc.d"; chmod 755 "$R/usr/sbin/policy-rc.d"
cat > "$R/root/deps.sh" <<'G'
set -e; [ ! -e /root/deps.ok ] || exit 0; export DEBIAN_FRONTEND=noninteractive
v() { dpkg-query -W -f='${Package} ${Version}\n' | grep -E '^(libwlroots|libgtk-3-0|libglib2.0-0|libgmobile0|libc6|libhandy|libfeedback|libgbinder|libglibutil|libofono|ofono|phoc|phosh|phosh-osk-stevia) ?' | grep -v -- -dev | sort; }
v > /tmp/v0; apt-get update -qq
apt-get install -y -qq --no-install-recommends git ca-certificates build-essential devscripts equivs > /dev/null
for n in phoc phosh keyboard callaudiod; do apt-get build-dep -y -qq --no-install-recommends -Pnodoc,nocheck /root/src/$n > /dev/null; done
# the speech button, the fingerprint module, the labs' tools
apt-get install -y -qq --no-install-recommends libsoup-3.0-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev libpam0g-dev libsystemd-dev grim wtype > /dev/null
# the plugin for calls
apt-get install -y -qq --no-install-recommends libglibutil-dev libgbinder-dev libgbinder-radio-dev ofono-dev libofonobinderpluginext-dev > /dev/null
v > /tmp/v1; diff /tmp/v0 /tmp/v1 || { echo "LIBS_CHANGED: the result would not fit the phone"; exit 1; }
touch /root/deps.ok
G
cat > "$R/root/build.sh" <<'G'
set -e; n=$1; bin=$2; shift 2; cd /root/src/$n; export DEB_BUILD_MAINT_OPTIONS=hardening=+all; eval "$(dpkg-buildflags --export=sh)"
rm -rf _build; meson setup _build --prefix=/usr --libdir=lib/aarch64-linux-gnu --sysconfdir=/etc --localstatedir=/var --libexecdir=libexec --buildtype=plain --wrap-mode=default "$@"
ninja -C _build; strip -o /root/$n.bin _build/$bin
G
chroot "$R" bash /root/deps.sh; echo "build tools ready"
one() { chroot "$R" bash /root/build.sh "$@" > "$W/$1.log" 2>&1 || { echo "$1 FAILED, see $W/$1.log"; tail -15 "$W/$1.log"; exit 1; }; echo "$1 built"; }
one phoc src/phoc -Dman=false -Dembed-wlroots=disabled -Dtests=false
one phosh src/phosh -Dsearchd=true -Dgtk_doc=false -Dman=false -Dtests=false -Dbindings-lib=false --force-fallback-for=gvc
one keyboard src/phosh-osk-stevia
one callaudiod src/callaudiod
cp "$T/fingerprint/pam_sfduo_finger.c" "$R/root/"; chroot "$R" sh -c 'cd /root; gcc -std=gnu17 -O2 -fPIC -shared -fvisibility=hidden -Wall -Wextra -Werror -Wformat=2 -Wconversion \
  -fstack-protector-strong -fstack-clash-protection -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=3 -mbranch-protection=standard \
  -Wl,-z,relro,-z,now,-z,noexecstack,-z,defs -o pam_sfduo_finger.so pam_sfduo_finger.c -lpam -lsystemd && strip pam_sfduo_finger.so'; echo "fingerprint module built"
chroot "$R" sh -c 'cd /root/src/qti && rm -rf build && make -s release' > "$W/qti.log" 2>&1 || { echo "qti FAILED, see $W/qti.log"; tail -15 "$W/qti.log"; exit 1; }; echo "calling plugin built"
sums() { (cd "$1"; rm -f SHA256SUMS; find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%P\n' | sort | xargs -d '\n' sha256sum > SHA256SUMS); }
S=$OUT/shell; F=$OUT/fingerprint; D=$OUT/speech; C=$OUT/calling; mkdir -p "$S" "$F" "$D" "$C"
for n in phoc phosh keyboard callaudiod; do cp "$R/root/$n.bin" "$S/$n"; done
cp "$T"/shell/* "$W/src/port/adaptation/shell/qcom,sm8150-mtp.json" "$T/scripts/phone/install-shell.sh" "$S/"
cp "$T"/fingerprint/* "$R/root/pam_sfduo_finger.so" "$T/shell/sfduo-fingerprint" "$T/scripts/phone/install-finger.sh" "$F/"
cp "$T"/speech/sfduo-speech* "$T/scripts/phone/install-speech.sh" "$D/"
cp "$T"/calling/* "$R/root/src/qti/build/release/qtibinderpluginext.so" "$R/root/src/qti/qti.conf" "$T/scripts/phone/install-calling.sh" "$C/"
sums "$S"; sums "$F"; sums "$C"; ls -l "$S"; echo "BUILD_OK: $OUT"
