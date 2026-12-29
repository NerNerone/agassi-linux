#!/usr/bin/env bash
# run on an x86_64 build host: nix-shell shell-kernel.nix --run ./build-kernel.sh
set -euo pipefail
W=$(cd "$(dirname "$0")" && pwd)
cd "$W/linux-msm89x7"
export ARCH=arm64 CROSS_COMPILE=aarch64-unknown-linux-gnu-
make -s defconfig pmos.config
scripts/kconfig/merge_config.sh -m .config "$W/agassi.config" >/dev/null
scripts/config -e DRM_PANEL_HUAWEI_AGASSI -m DRM_PANEL_HUAWEI_AGASSI
# only Qualcomm platforms: a smaller Image
for a in $(sed -n 's/^config \(ARCH_[A-Z0-9_]*\)$/\1/p' arch/arm64/Kconfig.platforms); do
  [ "$a" = ARCH_QCOM ] || scripts/config -d "$a"
done
make -s olddefconfig
for o in $(sed 's/=.*//' "$W/agassi.config"); do grep -q "^$o=" .config || echo "WARNING: $o not set"; done
make -j10 -s Image.gz dtbs
# lk2nd puts the DTB at +0x3400000; the kernel (incl. BSS) loads at +0x80000 and must end below it
size=$(od -An -td8 -j16 -N8 arch/arm64/boot/Image | tr -d ' ')
echo "kernel image_size: $size (max $((0x3380000)))"
[ "$size" -le $((0x3380000)) ] || { echo "ERROR: kernel too big for lk2nd load addresses"; exit 1; }
R="$W/initramfs"; rm -rf "$R"; mkdir -p "$R/bin"
cp "$BUSYBOX" "$R/bin/busybox"; install -m755 "$KEXEC" "$R/bin/kexec"; install -m755 "$W/init" "$R/init"
"$STATIC_CC" -static -Os -s "$W/reboot-bootloader.c" -o "$R/bin/reboot-bootloader"
(cd "$R" && find . | cpio -o -H newc --owner=0:0 | gzip -9) > "$W/initramfs.gz"
cat arch/arm64/boot/Image.gz arch/arm64/boot/dts/qcom/msm8917-huawei-agassi.dtb > "$W/Image.gz-dtb"
mkbootimg --kernel "$W/Image.gz-dtb" --ramdisk "$W/initramfs.gz" --base 0x80000000 --pagesize 2048 \
  --cmdline "lk2nd.pass-simplefb lk2nd.pass-ramoops console=tty0 panic=10 clk_ignore_unused pd_ignore_unused" \
  -o "$W/boot-test.img"
ls -l "$W/boot-test.img"
