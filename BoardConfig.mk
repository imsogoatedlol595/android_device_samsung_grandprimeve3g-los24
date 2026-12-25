#
# SPDX-License-Identifier: Apache-2.0
#
# Samsung Galaxy Grand Prime VE 3G (SM-G531H, grandprimeve3g)
# Inherits common SC7730SE mainline board configuration from gtelwifi.
#

include device/samsung/gtelwifi/BoardConfig.mk

GRANDPRIMEVE3G_PATH := device/samsung/grandprimeve3g

# Kernel: Linux 7.3.1 + gtelwifi-mainline patches (0001-0127)
#         + kernel-patches/grandprimeve3g.patch
TARGET_KERNEL_CONFIG_EXT := $(GRANDPRIMEVE3G_PATH)/configs/kernel/grandprimeve3g_android_defconfig
GTELWIFI_DTB_NAME := sc7730-samsung-grandprimeve3g

# Single-device dynamic super partition on GPT PARTNAME "SYSTEM" (mmcblk0p25).
# Unlike SM-T560 (SYSTEM + CSC), SM-G531H keeps super strictly on SYSTEM.
BOARD_SUPER_PARTITION_BLOCK_DEVICES := SYSTEM
BOARD_SUPER_PARTITION_SYSTEM_DEVICE_SIZE := 1572864000
BOARD_SUPER_PARTITION_CSC_DEVICE_SIZE :=
BOARD_SUPER_PARTITION_SIZE := 1572864000
# Reuse gtelwifi's group name so no stale group remains from the include.
BOARD_SUPER_PARTITION_GROUPS := gtelwifi_dynamic_partitions
BOARD_GTELWIFI_DYNAMIC_PARTITIONS_SIZE := 1568669696
BOARD_GTELWIFI_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext product vendor

# Boot/recovery partition sizes verified on SM-G531H (mmcblk0p20 / mmcblk0p21)
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216

# Wi-Fi (brcmfmac) and Bluetooth (btbcm/hci_uart) are built into the kernel
# on SM-G531H, with firmware embedded via CONFIG_EXTRA_FIRMWARE.
BOARD_VENDOR_KERNEL_MODULES_LOAD :=
BOARD_VENDOR_KERNEL_MODULES_OPTIONS_FILE :=

# Display: 5.0" 540x960 (~220 ppi -> hdpi)
TARGET_SCREEN_DENSITY := 240

# Radio: no RIL in alpha1 (Wi-Fi/BT only bring-up)
TARGET_NO_RADIOIMAGE := true
