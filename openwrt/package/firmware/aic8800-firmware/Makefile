# SPDX-License-Identifier: GPL-2.0-only
#
# AIC8800D80 USB WiFi 6 firmware blobs (proprietary, AIC semi-wisdom).
#
# Product decision 2026-12-19 (user): firmware ships with the image
# ("烧录完默认就可以用" — usable out of the box after flashing), so the
# blobs are committed to this repository instead of being user-supplied.
#
# Provenance: copied byte-identical from
#   https://github.com/ronnyf/AIC8800-Linux-Driver
#   fw/aic8800D80/ @ commit 21b1ece6d356efaad2c564e7632728eb9fac52b2
# The sha256 manifest of every file is recorded in SHA256SUMS (this package).
#
# Loaded by aic_load_fw (kmod-aic8800) from /lib/firmware/aic8800D80/
# (the driver's built-in default firmware path). The u02 blob set matches
# the chip revision of the LGX/Pandora-class dongle this product ships with
# (board-verified 2026-12-19: clean firmware upload, no timeout).

include $(TOPDIR)/rules.mk

PKG_NAME:=aic8800-firmware
PKG_VERSION:=1
PKG_RELEASE:=1

PKG_LICENSE:=Proprietary
PKG_LICENSE_FILES:=

include $(INCLUDE_DIR)/package.mk

define Package/aic8800-firmware
  SECTION:=firmware
  CATEGORY:=Firmware
  TITLE:=AIC8800D80 (WiFi 6) firmware blobs
  PKGARCH:=all
endef

define Package/aic8800-firmware/description
  Proprietary firmware for the AIC8800D80 USB WiFi 6 combo chip
  (LGX/Pandora-class dongles; USB IDs a69c:8d80 firmware-load mode,
  a69c:8d83 WiFi mode). Required by kmod-aic8800.
endef

define Build/Prepare
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/aic8800-firmware/install
	$(INSTALL_DIR) $(1)/lib/firmware/aic8800D80
	$(CP) ./files/aic8800D80/* $(1)/lib/firmware/aic8800D80/
endef

$(eval $(call BuildPackage,aic8800-firmware))
