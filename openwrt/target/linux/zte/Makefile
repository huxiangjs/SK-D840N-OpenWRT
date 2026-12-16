# SPDX-License-Identifier: GPL-2.0-only
#
# ZTE ZX279133 target — route-B kernel integration: the kernel is built from
# the ZX279133-Linux-Kernel git tree (CONFIG_KERNEL_GIT_CLONE_URI in the seed
# config), NOT from a patched vanilla tarball. Diverges from fxfall/ZWRT's
# target/linux/zte by design: no patches-7.3, no files/ layer (both already
# live in the kernel repo), no external-tree prohibition.

include $(TOPDIR)/rules.mk

BOARD:=zte
BOARDNAME:=ZTE SoCs
SUBTARGETS:=zx279133
FEATURES:=dt gpio ramdisk cpiogz squashfs usb nand pci pcie
KERNEL_PATCHVER:=7.3

DEVICE_TYPE:=basic

define Target/Description
	Build firmware for ZTE ZX279133 boards (SK-D840N): kernel from
	ZX279133-Linux-Kernel, UBIFS direct-root rootfs.
endef

include $(INCLUDE_DIR)/target.mk

$(eval $(call BuildTarget))