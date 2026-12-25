# LineageOS 24.0 Device Tree — Samsung Galaxy Grand Prime VE 3G (`SM-G531H`, `grandprimeve3g`)

Mainline **Linux 7.3.1** device tree for **Samsung Galaxy Grand Prime VE 3G (`SM-G531H` / `grandprimeve3g`, Spreadtrum SC8830 / SC7730SE, 32-bit ARMv7)**.

Inherits common SC7730SE mainline bring-up configuration from `device/samsung/gtelwifi` (`denizkoekden/gtelwifi-lineageos`).

## Hardware Status (Alpha 1)

| Subsystem | Status | Details |
|---|---|---|
| Display | Working | Himax HX8389C (`540x960` portrait), `sprd-dispc` / `simplefb` takeover |
| GPU | Working | Mali-400 MP2 (`Mesa lima`, OpenGL ES 2.0) |
| Touch | Working | Zinitix BT541 (`I2C1 @ 0x20`, IRQ GPIO 153, LDO GPIO 152) |
| Backlight | Partial | KTD3102 wired as binary `gpio-backlight` (GPIO 234); overlay clamps slider >= 0.55 |
| Keys | Working | Power (EIC 2), Vol Down (EIC 10), Home (GPIO 113), Vol Up (`sc8830-keypad`) |
| Audio | Working | SC2723 codec + VBC + headphone jack detect (GPIO 237) |
| Wi-Fi | Working | BCM43430A1 SDIO built-in (`brcmfmac.feature_disable=0x2000`, stock 26 MHz NVRAM) |
| Bluetooth | Working | BCM43430A1 UART0 serdev built-in (stock 26 MHz `.hcd`) |
| Accelerometer | Working | ST LIS2HH12 (`I2C2 @ 0x1d`) |
| Battery / FG | Partial | SC2723 fuel gauge (2600 mAh, `rsense 20.3 mOhm`); no SM5701 charger driver yet |
| USB / MUIC | Working | `dwc2` configfs (`20200000.usb`) + SM5504 MUIC (`i2c-gpio 150/151 @ 0x14`) |
| microSD | Working | SDIO0 (`20300000.mmc`), CD GPIO 71 |
| Cellular / RIL | Not implemented | 3G modem driver/HAL not yet ported |
| Cameras | Not implemented | Sensor DTS/firmware not yet ported |

## Key Differences from `gtelwifi` (`SM-T560`)

- **Display:** `540x960` qHD (`240 dpi`, `hdpi`), micro-USB charging ripple at bottom edge (`0.5, 1.0`).
- **Super partition:** single physical GPT partition `SYSTEM` (`mmcblk0p25`, `1,572,864,000` bytes) instead of `SYSTEM + CSC`.
- **Kernel:** `sc7730-samsung-grandprimeve3g.dtb` (multi-revision `sprd,sc-id` triples `0..5` for `mkbootimg_sprd.py`), built-in Wi-Fi/BT (`BOARD_VENDOR_KERNEL_MODULES_LOAD` cleared).
- **RAM:** ~942 MiB usable (`1024 MiB` minus `32 MiB` CP modem carve-out and framebuffer/ramoops) — `ro.config.low_ram=true` + 512 MiB `zram0` (`lzo-rle`).
- **Backlight:** static overlay sets `config_screenBrightnessSettingMinimumFloat=0.55` and default `1.0` so binary `gpio-backlight` never turns off accidentally.
- **Battery:** 2600 mAh `power_profile.xml`.

## Partition Layout (Never touch `SBOOT`, `PARAM`, `efs`, `RECOVERY`, or GPT)

| GPT `PARTNAME` | Block Device | Usage |
|---|---|---|
| `KERNEL` | `mmcblk0p20` (16 MiB) | SPRD v0 `boot.img` (`zImage` + lz4 ramdisk + `dt.img`) |
| `RECOVERY` | `mmcblk0p21` (16 MiB) | Keep TWRP here for rescue |
| `SYSTEM` | `mmcblk0p25` (`1,572,864,000` B) | Single-device dynamic `super` (`system`, `system_ext`, `product`, `vendor`) |
| `HIDDEN` | `mmcblk0p26` (~22 MiB) | `/metadata` (ext4) |
| `userdata` | `mmcblk0p27` | `/data` (ext4, Adiantum fscrypt v2) |
| `efs` | `mmcblk0p17` | Read-only factory BT/Wi-Fi addresses |

## Directory Structure

```text
device/samsung/grandprimeve3g/
├── Android.bp
├── AndroidProducts.mk
├── BoardConfig.mk
├── device.mk
├── lineage_grandprimeve3g.mk
├── README.md
├── configs/kernel/grandprimeve3g_android_defconfig
├── kernel-patches/
│   ├── grandprimeve3g.patch
│   └── sc7730-samsung-grandprimeve3g.dts
├── local_manifests/grandprimeve3g.xml
├── overlay-lineage/frameworks/base/packages/SystemUI/res/values/dimens.xml
├── overlay-static/frameworks/base/core/res/res/
│   ├── values/config.xml
│   └── xml/power_profile.xml
├── proprietary/README.md
├── rootdir/etc/init.grandprimeve3g.rc
└── tools/pack_boot.py
```

## Building

### 1. Full LineageOS 24.0 build
1. Place this directory at `device/samsung/grandprimeve3g/` alongside `device/samsung/gtelwifi/` (see `local_manifests/grandprimeve3g.xml`).
2. Prepare `kernel/samsung/gtelwifi`:
   - Start from Linux **v7.3.1**.
   - Apply patches `0001-0127` from `denizkoekden/gtelwifi-mainline` (`lineageos` branch).
   - Apply `kernel-patches/grandprimeve3g.patch`.
3. Provide Wi-Fi/BT firmware per `proprietary/README.md` and set `CONFIG_EXTRA_FIRMWARE_DIR` in `configs/kernel/grandprimeve3g_android_defconfig`.
4. Apply `gtelwifi-lineageos/lineageos/patches/<project>/*.patch` in the LineageOS tree.
5. Build:
   ```bash
   source build/envsetup.sh
   breakfast grandprimeve3g
   m
   ```

### 2. Standalone kernel + `boot.img` repack
```bash
cp configs/kernel/grandprimeve3g_android_defconfig <kernel-src>/.config
# edit CONFIG_EXTRA_FIRMWARE_DIR in .config
make -C <kernel-src> ARCH=arm CROSS_COMPILE=arm-linux-gnu- -j4 olddefconfig zImage dtbs
python3 tools/pack_boot.py \
  --zimage <kernel-src>/arch/arm/boot/zImage \
  --ramdisk <ramdisk.lz4> \
  --dtb <kernel-src>/arch/arm/boot/dts/unisoc/sc7730-samsung-grandprimeve3g.dtb \
  --dtc <kernel-src>/scripts/dtc/dtc \
  --out boot_g531h.img
```

## Known Notes
- **`/metadata/gtelwifi/` logs:** `gtelwifi-bootlog.sh` in the base `gtelwifi` tree writes rotated logs into the small 22 MiB `HIDDEN` (`/metadata`) partition; `init.grandprimeve3g.rc` prunes older `.log.1`/`.log.2` files on boot.
- **No `CONFIG_DRM_FBDEV_EMULATION`:** mainline kernel uses `sprd-dispc` DRM KMS directly (no `/dev/fb0`).
- **Dual-boot note:** if using an on-device boot menu (`dualboot_init`), keep `boot.img` under 16 MiB and never overwrite `SYSTEM` or `RECOVERY` when updating `KERNEL`.
