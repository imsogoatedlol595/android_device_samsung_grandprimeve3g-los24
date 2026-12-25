#
# SPDX-License-Identifier: Apache-2.0
#
# Samsung Galaxy Grand Prime VE 3G (SM-G531H, grandprimeve3g)
# LineageOS 24.0 (Android 17, armv7) on mainline Linux 7.3.1.
#

# PRODUCT_SHIPPING_API_LEVEL 19 (inherited from gtelwifi/device.mk) would pull
# legacy HIDL CAS/OMX services rejected by FCM 202604.
TARGET_REQUIRES_HIDL_CAS_HAL := false
TARGET_SUPPORTS_OMX_SERVICE := false

# Bring-up: keep androidboot.selinux=permissive effective and adb insecure
# while SELinux policy is finalized for SM-G531H.
WITH_ADB_INSECURE := true

# Base AOSP + LineageOS phone profile (mini)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, vendor/lineage/config/common_mini_phone.mk)

$(call inherit-product, device/samsung/grandprimeve3g/device.mk)

PRODUCT_NAME := lineage_grandprimeve3g
PRODUCT_DEVICE := grandprimeve3g
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-G531H
PRODUCT_MANUFACTURER := samsung
