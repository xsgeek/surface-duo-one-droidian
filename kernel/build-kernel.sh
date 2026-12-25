#!/bin/bash
# build-kernel.sh: the Surface Duo's kernel (4.14.357) with its sound and Wi-Fi modules.
# Runs on Arm64 and on Intel/AMD Linux, WSL included: Ubuntu 24.04 with
#   apt install clang-18 lld-18 llvm-18 build-essential binutils-aarch64-linux-gnu bc bison flex libssl-dev libelf-dev python3 git curl kmod rsync cpio
# Needs no root, about 6 GB, and touches no phone. Settings: WORK (./work), JOBS (all), CLANG (18), SUFFIX (c18: the end of the release name).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); WORK=$(realpath -m "${WORK:-$here/work}"); J=${JOBS:-$(nproc)}; v=${CLANG:-18}; export AZBUILDVER=${SUFFIX:-c18}
LINEAGE=4a6b6ab5a1e403c66326d8591d9f8f357c8a1eb7      # LineageOS android_kernel_qcom_sm8150, branch lineage-20
QUALCOMM=f9be2ad0aedd9a6fd60333fecbfaa79d966a1d1f     # the Qualcomm commit Microsoft's sources stand on, part of the same repository
KERNEL=$(cat "$here/COMMIT")                         # our branch, in duo-on-lineage.bundle
MS=surfaceduo/11/2022.902.48                          # Microsoft's release, for the Wi-Fi driver
case $WORK in *[[:space:]]*) echo "the path of WORK must not contain spaces"; exit 1;; /mnt/[a-z]/*) echo "build inside the Linux file system, not on a Windows drive: set WORK"; exit 1;; esac
miss=; for t in clang-$v ld.lld-$v llvm-ar-$v llvm-nm-$v llvm-objcopy-$v aarch64-linux-gnu-as make gcc g++ bc bison flex python3 git curl modinfo modprobe rsync cpio; do PATH=$PATH:/sbin:/usr/sbin command -v $t > /dev/null || miss="$miss $t"; done
[ -z "$miss" ] || { echo "missing:$miss (see the apt line at the top of this script)"; exit 1; }
export PATH=$PATH:/sbin:/usr/sbin; mkdir -p "$WORK"; cd "$WORK"; K=$WORK/linux; O=$WORK/build; W=$WORK/wlan; OUT=$WORK/out

echo "== sources"
if [ ! -d "$K/.git" ]; then git init -q "$K"; git -C "$K" remote add origin https://github.com/LineageOS/android_kernel_qcom_sm8150.git; fi
if ! git -C "$K" cat-file -e "$KERNEL^{commit}" 2> /dev/null; then
  git -C "$K" fetch -q --depth 1 origin $LINEAGE $QUALCOMM
  git -C "$K" update-ref refs/heads/lineage $LINEAGE; git -C "$K" update-ref refs/heads/qualcomm $QUALCOMM
  git -C "$K" fetch -q "$here/duo-on-lineage.bundle" "duo:refs/remotes/bundle/duo"
  git -C "$K" checkout -q -b "duo-${KERNEL:0:12}" "$KERNEL"   # only the first time: later runs build what is checked out, your changes included
fi
[ "$(git -C "$K" rev-parse HEAD)" = "$KERNEL" ] && git -C "$K" diff --quiet HEAD || echo "note: building your own changes, not $KERNEL as it is"
for p in "qcacld-3.0 qcacld-3..0" "qca-wifi-host-cmn qca-wifi-host-cmn" "fw-api fw-api"; do set -- $p
  [ -f "$W/.$1" ] || { rm -rf "${W:?}/$1"; mkdir -p "$W/$1"; curl -fsSL --retry 5 "https://codeload.github.com/xsgeek/surface-duo-oss-platform.vendor.qcom-opensource.wlan.$2/tar.gz/refs/heads/$MS" | tar -xz -C "$W/$1" --strip-components=1; touch "$W/.$1"; }
done
[ -f "$W/.patched" ] || { patch -s -d "$W" -p1 < "$here/wlan-4.14.357.patch"; touch "$W/.patched"; }

MK=(make -j"$J" O="$O" ARCH=arm64 CC=clang-$v cc-name=clang LD=ld.lld-$v AR=llvm-ar-$v LLVM_AR=llvm-ar-$v LLVM_NM=llvm-nm-$v NM=llvm-nm-$v
  OBJCOPY=llvm-objcopy-$v OBJDUMP=llvm-objdump-$v STRIP=llvm-strip-$v READELF=llvm-readelf-$v HOSTCC=gcc HOSTCXX=g++
  CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu-)
failed() { echo "FAILED: $1"; grep -aE 'error:|undefined|No rule|\*\*\*' "$2" | sort | uniq -c | head -30; exit 1; }
cd "$K"; mkdir -p "$O"; F=droidian/common_fragments; s=$(date +%s)

echo "== settings"
{ "${MK[@]}" vendor/surfaceduo_defconfig
  ARCH=arm64 scripts/kconfig/merge_config.sh -O "$O" -m "$O/.config" $F/halium.config $F/droidian.config $F/container.config droidian/surfaceduo.config droidian/surfaceduo-perf.config
  "${MK[@]}" olddefconfig; } > "$WORK/config.log" 2>&1 || failed settings "$WORK/config.log"

echo "== kernel ($J jobs, $(uname -m))"
"${MK[@]}" "KCFLAGS=-I$K/drivers/pinctrl" Image.gz dtbs modules > "$WORK/kernel.log" 2>&1 || failed kernel "$WORK/kernel.log"

echo "== Wi-Fi"
"${MK[@]}" M="$W/qcacld-3.0" WLAN_ROOT="$W/qcacld-3.0" WLAN_COMMON_ROOT=../qca-wifi-host-cmn WLAN_COMMON_INC="$W/qca-wifi-host-cmn" WLAN_FW_API="$W/fw-api" \
  MODNAME=wlan WLAN_PROFILE=default CONFIG_QCA_CLD_WLAN=m "KCFLAGS=-Wno-error -I$K/drivers/pinctrl" modules > "$WORK/wlan.log" 2>&1 || failed Wi-Fi "$WORK/wlan.log"

echo "== result"
R=$(cat "$O/include/config/kernel.release"); M=$OUT/modules/$R; rm -rf "${OUT:?}"; mkdir -p "$M/audio"
cp "$O/arch/arm64/boot/Image.gz" "$OUT/"; grep '^CONFIG_' "$O/.config" | LC_ALL=C sort > "$OUT/config"
llvm-strip-$v --strip-debug -o "$M/wlan.ko" "$W/qcacld-3.0/wlan.ko"
find "$O/techpack/audio" -name '*_dlkm.ko' | while read -r f; do llvm-strip-$v --strip-debug -o "$M/audio/$(basename "$f")" "$f"; done
# every function a module takes from the kernel or another module must carry the checksum it was built with
cat "$O/Module.symvers" $(find "$O/techpack/audio" "$W/qcacld-3.0" -name Module.symvers) | awk '{print $2,$1}' | LC_ALL=C sort -u > "$OUT/symbols"
for m in "$M/wlan.ko" "$M"/audio/*.ko; do modprobe --dump-modversions "$m"; done | awk '
  function h(x) { x = tolower(x); sub(/^0x0*/, "", x); return x }
  NR == FNR { c[$1] = h($2); next } { n++; if (!($2 in c) || c[$2] != h($1)) { print "WRONG CHECKSUM", $2; bad = 1 } }
  END { print "module checksums: " n+0 " checked"; exit bad || !n }' "$OUT/symbols" -
tar -C "$OUT/modules" -czf "$OUT/modules-$R.tar.gz" "$R"
echo "release:  $R"; echo "sound:    $(ls "$M/audio" | wc -l) modules"
echo "settings: $(wc -l < "$OUT/config"), sha256 $(sha256sum < "$OUT/config" | cut -c1-16)"
echo "symbols:  $(wc -l < "$OUT/symbols"), sha256 $(sha256sum < "$OUT/symbols" | cut -c1-16)"
echo "time:     $((($(date +%s)-s)/60)) min $((($(date +%s)-s)%60)) s"; ls -l "$OUT"; echo KERNEL_BUILD_OK
