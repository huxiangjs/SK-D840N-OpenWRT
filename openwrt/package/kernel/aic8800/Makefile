# SPDX-License-Identifier: GPL-2.0-only
#
# AIC8800D80 USB WiFi 6 driver (out-of-tree vendor driver, =m).
#
# Source base: https://github.com/ronnyf/AIC8800-Linux-Driver — claims kernel
# 6.0~7.3 support (CI-tested against upstream v7.3). Pinned commit below
# builds against our 7.3.8 kernel; the ONLY source modification is enabling
# CONFIG_SUPPORT_REALTIME_CHANGE_MAC (runtime MAC change) in Build/Prepare —
# required for netifd/hostapd AP mode (bssid= -> SIOCSIFHWADDR), see below.
# Board-verified 2026-12-19: mode-switch -> firmware upload -> wlan0 up.
#
# Dongle bring-up chain (all bench-verified 2026-12-19):
#   1111:1111 (MSC CD-ROM, "LGX WIFI6")
#     -> aic8800-msw fires 16-byte vendor SCSI cmd FD..F2 (SG_IO on /dev/sdX)
#   a69c:8d80 (firmware-load mode)
#     -> aic_load_fw binds, uploads the blobs from aic8800-firmware
#        (/lib/firmware/aic8800D80/, u02 set)
#   a69c:8d83 (WiFi mode)
#     -> aic8800_fdrv binds -> wlan0
#
# The mode-switch tool + watcher daemon ship with this package. The watcher
# (/usr/sbin/aic8800-msw-watch) is a resident procd daemon that polls sysfs
# (procd has no generic hotplug dispatch for plain USB adds, and boot-time
# enumeration races past procd's hotplug listener entirely -- verified: no
# hotplug event at boot). It ALSO loads both modules itself, from user space:
# a modules.d autoload would probe them in kworker context, whose fs root is
# the empty initial rootfs, so the vendor driver's filp_open() of the firmware
# blobs fails (device stuck at 8d80). Hence no AUTOLOAD -- see the KernelPackage
# comment. Same resident-daemon shape as the usbmode package.
#
# cfg80211 is built into the kernel (CONFIG_CFG80211=y in
# target/linux/zte/zx279133/config-7.3) — deliberately NOT the OpenWrt
# kmod-cfg80211 package: 25.12's is backports-6.18-based, while this vendor
# driver targets the upstream cfg80211 API directly.
#
# Firmware blobs: separate package aic8800-firmware (committed to this repo
# per product decision 2026-12-19), pulled in via DEPENDS below.

include $(TOPDIR)/rules.mk

PKG_NAME:=aic8800
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/ronnyf/AIC8800-Linux-Driver.git
PKG_SOURCE_VERSION:=21b1ece6d356efaad2c564e7632728eb9fac52b2
# No PKG_MIRROR_HASH: same trust model as the kernel git pin (commit-hash
# pinned; download goes through the rawgit clone+archive fallback).

include $(INCLUDE_DIR)/kernel.mk
include $(INCLUDE_DIR)/package.mk

define KernelPackage/aic8800
  SUBMENU:=Wireless Drivers
  TITLE:=AIC8800D80 USB WiFi 6 driver
  DEPENDS:=+aic8800-firmware
  FILES:= \
	$(PKG_BUILD_DIR)/drivers/aic8800/aic_load_fw/aic_load_fw.ko \
	$(PKG_BUILD_DIR)/drivers/aic8800/aic8800_fdrv/aic8800_fdrv.ko
  # No AUTOLOAD on purpose: the modules must be loaded from user space (the
  # aic8800-msw-watch daemon), NOT by the boot-time modules.d autoload. A
  # modules.d-triggered USB probe runs in kworker context, whose fs root is the
  # empty initial rootfs, so the vendor driver's filp_open() of the firmware
  # blobs fails and the device sticks at a69c:8d80. The watcher insmods them
  # instead (probe runs synchronously in its user-space context). See the
  # watcher header for the full rationale.
endef

define KernelPackage/aic8800/description
  Out-of-tree driver for AIC8800D80 USB WiFi 6 combo chips (LGX/Pandora-class
  dongles). Includes the MSC mode-switch tool and watcher daemon required to
  take the dongle out of its CD-ROM emulation mode.
endef

# Runs after the .ko install + modules.d generation (KernelPackage macro).
define KernelPackage/aic8800/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/etc/init.d
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/aic8800-msw $(1)/usr/sbin/aic8800-msw
	$(INSTALL_BIN) ./files/aic8800-msw-watch $(1)/usr/sbin/aic8800-msw-watch
	$(INSTALL_BIN) ./files/aic8800-msw.init $(1)/etc/init.d/aic8800-msw
endef

define Build/Prepare
	$(call Build/Prepare/Default)
	# SK-D840N: enable runtime MAC change in the vendor driver. netifd's
	# mac80211.sh always emits bssid=<macaddr> for AP vifs, and hostapd's
	# bssid= path calls SIOCSIFHWADDR (linux_set_ifhwaddr) during driver
	# init. The vendor driver ships ndo_set_mac_address behind
	# CONFIG_SUPPORT_REALTIME_CHANGE_MAC (default n in its Makefile); without
	# it the SIOCSIFHWADDR fails with "Not supported" and hostapd aborts with
	# "nl80211 driver initialization failed" -> AP never comes up. Flipping the
	# flag to y registers rwnx_set_mac_address (standard eth_mac_addr
	# implementation + wdev.address sync), which hostapd's set-then-restore
	# sequence uses to pass. Board-verified 2026-12-19: MAC set succeeds
	# (d6 then back to d5) and hostapd AP-ENABLED with bssid= present.
	sed -i 's/^CONFIG_SUPPORT_REALTIME_CHANGE_MAC = n/CONFIG_SUPPORT_REALTIME_CHANGE_MAC = y/' \
		$(PKG_BUILD_DIR)/drivers/aic8800/aic8800_fdrv/Makefile
endef

define Build/Compile
	$(TARGET_MAKE_ENV) $(MAKE) -C $(PKG_BUILD_DIR)/drivers/aic8800 \
		KDIR=$(LINUX_DIR) ARCH=$(LINUX_KARCH) CROSS_COMPILE=$(KERNEL_CROSS) \
		modules
	$(TARGET_CC) $(TARGET_CFLAGS) -o $(PKG_BUILD_DIR)/aic8800-msw \
		$(PKG_BUILD_DIR)/aic8800-msw.c
endef

$(eval $(call KernelPackage,aic8800))
