# SPDX-License-Identifier: GPL-2.0-only
#
# Skyworth SK-D840N — ZTE ZX279133 (2x Cortex-A53 @1GHz, 512MiB DDR3) 10G-PON
# ONU repurposed as a router. PON side unused; 2.5G port = WAN, 3x 1G = LAN.
#
# Boot chain (owned by the separate ZX279133-Bootloader project):
#   boot0 -> SPL -> BL31 (TF-A, EL3) -> U-Boot (EL2) -> booti raw arm64 Image
#
# MTD layout (SPI-NAND GD5F2GM7UE; partitioned by U-Boot's mtdparts=, the DTS
# carries zero partitions):
#   boot    2M @0x0         bootloader + env
#   kernel 32M @0x200000    raw arm64 Image
#   dtb      1M @0x2200000  zx279133-skyworth-sk-d840n.dtb
#   ubi   221M @0x2300000   TWO UBIFS volumes: "rootfs" (RO overlay lower)
#                           + "rootfs_data" (RW overlay upper)
#
# Kernel cmdline (from U-Boot; UNCHANGED for the dual-volume layout — U-Boot is
# volume-agnostic, the overlay is assembled in userspace by mount_root/fopivot):
#   console=ttyAMA0,115200n8 rw root=ubi0:rootfs rootfstype=ubifs ubi.mtd=ubi
#   (+ mtdparts= / ethaddr= appended by U-Boot's bootargs hook)
#
# Rootfs image (v2): board-proven UBIFS geometry, now DUAL-VOLUME. A fixed
# read-only "rootfs" (overlay lower) + a pre-formatted read-write "rootfs_data"
# (overlay upper). No squashfs, NO standard sysupgrade: upgrades are full
# reflashes via the U-Boot web updater / TFTP. The ubi partition MUST be fully
# erased before writing a new rootfs image (stale UBI image_seq counters break
# UBI attach -> boot panic loop).
#
# UBI geometry, board-proven (kernel UBI code + boot log; see REA project
# 002_zx279133_kernel/UBIFS_ROOTFS_BUILD.md):
#   PEB 131072, LEB 126976 (= PEB - data_off 4096), VID hdr offset 2048,
#   min-I/O 2048. The ubi partition is 1768 PEB; fixed overhead is 40 PEB
#   (bad-block reserve) + ~4 PEB (UBI internal) = 44, leaving 1724 LEB of
#   volume budget, split into two fixed (non-autoresize) volumes:
#     rootfs        264 LEB =  32.0 MiB  (RO overlay lower)
#     rootfs_data  1460 LEB = 176.8 MiB  (RW overlay upper, pre-formatted)
SK_D840N_UBI_PEB         := 131072
SK_D840N_UBI_MIN_IO      := 2048
SK_D840N_UBI_LEB         := 126976
SK_D840N_UBI_ROOTFS_LEB  := 264
SK_D840N_UBI_DATA_LEB    := 1460
SK_D840N_UBI_JOURNAL     := 2097152
SK_D840N_UBI_ROOTFS_SIZE := 33521664
SK_D840N_UBI_DATA_SIZE   := 185384960

# Emit the board device tree as a standalone flashable artifact. The dtb is
# compiled by Device/Build/dtb from the kernel tree's DTS (Route B: DTS_DIR
# points into the kernel build tree), reachable transitively via image_prepare.
define Build/board-dtb
	cp $(KDIR)/image-$(notdir $(DEVICE_DTS)).dtb $@
endef

# Build the DUAL-VOLUME UBIFS rootfs (v2 overlay):
#   rootfs      = full TARGET_DIR, fixed 264-LEB volume (RO overlay lower)
#   rootfs_data = pre-formatted EMPTY UBIFS, fixed 1460-LEB volume (RW upper)
# rootfs_data is pre-formatted (not left raw) because OpenWrt has no clean
# first-boot mkfs.ubifs path for it (the first-boot formatter only does
# mkfs.ext4/f2fs on block devices; switch2jffs is jffs2-only). An empty UBIFS
# identifies as FS_UBIFS on first boot -> mount_overlay -> persistent overlay
# immediately; fopivot then creates upper/ + work/ on it. Geometry stays
# board-proven: mkfs.ubifs -m 2048 -e 126976 -x none -U; ubinize -p/m unchanged.
define Build/board-ubinize-rootfs
	$(STAGING_DIR_HOST)/bin/mkfs.ubifs -m $(SK_D840N_UBI_MIN_IO) -e $(SK_D840N_UBI_LEB) -c $(SK_D840N_UBI_ROOTFS_LEB) -j $(SK_D840N_UBI_JOURNAL) -x none -U -r $(TARGET_DIR) -o $@.rootfs.ubifs
	mkdir -p $(BUILD_DIR)/sk-d840n-rootfs-data
	$(STAGING_DIR_HOST)/bin/mkfs.ubifs -m $(SK_D840N_UBI_MIN_IO) -e $(SK_D840N_UBI_LEB) -c $(SK_D840N_UBI_DATA_LEB) -j $(SK_D840N_UBI_JOURNAL) -x none -U -r $(BUILD_DIR)/sk-d840n-rootfs-data -o $@.rootfs_data.ubifs
	rm -rf $(BUILD_DIR)/sk-d840n-rootfs-data
	printf '[rootfs]\nmode=ubi\nvol_id=0\nvol_name=rootfs\nimage=%s\nvol_size=%d\n' '$@.rootfs.ubifs' $(SK_D840N_UBI_ROOTFS_SIZE) > $@.ubinize.cfg
	printf '[rootfs_data]\nmode=ubi\nvol_id=1\nvol_name=rootfs_data\nimage=%s\nvol_size=%d\n' '$@.rootfs_data.ubifs' $(SK_D840N_UBI_DATA_SIZE) >> $@.ubinize.cfg
	$(STAGING_DIR_HOST)/bin/ubinize -o $@ -p $(SK_D840N_UBI_PEB) -m $(SK_D840N_UBI_MIN_IO) $@.ubinize.cfg
	rm -f $@.rootfs.ubifs $@.rootfs_data.ubifs $@.ubinize.cfg
endef

define Device/skyworth_sk_d840n
  DEVICE_VENDOR := Skyworth
  DEVICE_MODEL := SK-D840N
  DEVICE_TITLE := Skyworth SK-D840N

  # DTS lives in the kernel tree (Route B); Device/Default already sets
  # DEVICE_DTS_DIR := $(DTS_DIR)/zte.
  DEVICE_DTS := zx279133-skyworth-sk-d840n

  # U-Boot boots a raw arm64 Image via booti: no FIT / uImage wrapper.
  KERNEL := kernel-bin
  KERNEL_INSTALL := 1
  # The kernel partition is 32 MiB; refuse an Image that does not fit.
  KERNEL_SIZE := 32m

  # Flash artifacts: standalone dtb + ubinize'd DUAL-VOLUME UBIFS rootfs.
  ARTIFACTS := dtb rootfs.ubinized
  ARTIFACT/dtb := board-dtb
  ARTIFACT/rootfs.ubinized := board-ubinize-rootfs
endef

TARGET_DEVICES += skyworth_sk_d840n

# image.mk's Device/Build/artifact adds a "<device>-images" prerequisite to every
# ARTIFACT rule (so artifacts can depend on the device's standard IMAGES). This
# device ships only flash artifacts and defines no IMAGES, so that prerequisite
# would have no rule; provide an empty one.
.PHONY: skyworth_sk_d840n-images
skyworth_sk_d840n-images: