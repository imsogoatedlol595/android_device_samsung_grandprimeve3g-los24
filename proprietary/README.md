# Proprietary Firmware (Not Included)

No proprietary Samsung firmware blobs are committed inside this device tree.

To build with working Wi-Fi and Bluetooth on **SM-G531H (26 MHz BCM43430A1)**, place these files in your kernel `CONFIG_EXTRA_FIRMWARE_DIR` (and optionally in `proprietary/brcm/`):

1. `brcm/brcmfmac43430-sdio.samsung,grandprimeve3g.txt`
   - Extracted from stock SM-G531H `nvram_net.txt` (26 MHz variant, convert CRLF -> LF).
2. `brcm/BCM43430A1.hcd`
   - Extracted from stock SM-G531H `BCM43430A1_V0025.0070.hcd` (26 MHz variant).
3. From `linux-firmware` (redistributable):
   - `brcm/brcmfmac43430-sdio.bin`
   - `brcm/brcmfmac43430-sdio.clm_blob`
   - `regulatory.db`
   - `regulatory.db.p7s`

Update `CONFIG_EXTRA_FIRMWARE_DIR` in `configs/kernel/grandprimeve3g_android_defconfig` to point to that directory before compiling the kernel.
