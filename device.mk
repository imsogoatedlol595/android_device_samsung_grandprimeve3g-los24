#
# SPDX-License-Identifier: Apache-2.0
#
# Samsung Galaxy Grand Prime VE 3G (SM-G531H, grandprimeve3g)
# Inherits mainline SC7730SE device configuration from device/samsung/gtelwifi.
#

# Separate variable because gtelwifi/device.mk overwrites DEVICE_PATH.
GRANDPRIMEVE3G_PATH := device/samsung/grandprimeve3g

$(call inherit-product, device/samsung/gtelwifi/device.mk)

PRODUCT_SOONG_NAMESPACES += \
    $(GRANDPRIMEVE3G_PATH)

# Device characteristics & display geometry (5.0" qHD portrait, 540x960, hdpi)
PRODUCT_CHARACTERISTICS := default
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi
TARGET_SCREEN_WIDTH := 540
TARGET_SCREEN_HEIGHT := 960

# 1 GiB RAM (~942 MiB usable), 32-bit ARMv7 only: keep Go/low-RAM profile
PRODUCT_IS_GO := true

# Prepend SM-G531H overlays ahead of gtelwifi so device-specific values win:
#  - overlay-static: 2600 mAh power_profile.xml + gpio-backlight safe minimum (>= 0.55)
#  - overlay-lineage: bottom-centered micro-USB port for charging ripple
DEVICE_PACKAGE_OVERLAYS := \
    $(GRANDPRIMEVE3G_PATH)/overlay-static \
    $(GRANDPRIMEVE3G_PATH)/overlay-lineage \
    $(DEVICE_PACKAGE_OVERLAYS)
PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += \
    $(GRANDPRIMEVE3G_PATH)/overlay-static

# SM-G531H init overrides (gpio-backlight, /metadata/gtelwifi guard, no s5k4ecgx)
PRODUCT_COPY_FILES += \
    $(GRANDPRIMEVE3G_PATH)/rootdir/etc/init.grandprimeve3g.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.grandprimeve3g.rc

# Optional stock 26 MHz Wi-Fi NVRAM & BT patchram (never committed to git;
# see proprietary/README.md). If placed in proprietary/, copy to /vendor/firmware/brcm/.
GRANDPRIMEVE3G_PROP := $(GRANDPRIMEVE3G_PATH)/proprietary
PRODUCT_COPY_FILES += \
    $(foreach f,$(wildcard $(GRANDPRIMEVE3G_PROP)/brcm/*), \
        $(f):$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/$(notdir $(f)))

# Extra low-RAM / display properties tailored for SM-G531H (942 MiB RAM)
PRODUCT_VENDOR_PROPERTIES += \
    ro.config.low_ram=true \
    ro.sf.lcd_density=240 \
    persist.sys.disable_rescue=true
