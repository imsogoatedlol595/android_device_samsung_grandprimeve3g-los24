#!/usr/bin/env bash
# Standalone helper to build Linux 7.3.1 zImage + DTB and pack a boot.img
# for SM-G531H (grandprimeve3g).
#
# Usage:
#   tools/build-boot.sh <kernel-src> <ramdisk.lz4> <firmware-dir> [out-boot.img]
set -euo pipefail

if [ "$#" -lt 3 ] || [ "$#" -gt 4 ]; then
    echo "Usage: $0 <kernel-src> <ramdisk.lz4> <firmware-dir> [out-boot.img]" >&2
    exit 1
fi

DEVICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_SRC="$(realpath "$1")"
RAMDISK="$(realpath "$2")"
FW_DIR="$(realpath "$3")"
OUT_IMG="${4:-$PWD/boot_grandprimeve3g.img}"
KOUT="${KOUT:-$KERNEL_SRC/out-grandprimeve3g}"
CROSS_COMPILE="${CROSS_COMPILE:-arm-linux-gnu-}"
JOBS="${JOBS:-$(nproc)}"

mkdir -p "$KOUT"
cp "$DEVICE_DIR/configs/kernel/grandprimeve3g_android_defconfig" "$KOUT/.config"
sed -i "s|^CONFIG_EXTRA_FIRMWARE_DIR=.*|CONFIG_EXTRA_FIRMWARE_DIR=\"$FW_DIR\"|" "$KOUT/.config"

make -C "$KERNEL_SRC" O="$KOUT" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" olddefconfig
make -C "$KERNEL_SRC" O="$KOUT" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" -j"$JOBS" zImage dtbs

python3 "$DEVICE_DIR/tools/pack_boot.py" \
    --zimage "$KOUT/arch/arm/boot/zImage" \
    --ramdisk "$RAMDISK" \
    --dtb "$KOUT/arch/arm/boot/dts/unisoc/sc7730-samsung-grandprimeve3g.dtb" \
    --dtc "$KOUT/scripts/dtc/dtc" \
    --out "$OUT_IMG"

md5sum "$OUT_IMG"
ls -lh "$OUT_IMG"
