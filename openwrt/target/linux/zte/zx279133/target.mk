# SPDX-License-Identifier: GPL-2.0-only

ARCH:=aarch64
SUBTARGET:=zx279133
BOARDNAME:=ZX279133 based boards
CPU_TYPE:=cortex-a53
KERNELNAME:=Image dtbs

# DEFAULT_PACKAGES: fill per-device in the image phase; ZWRT's SoC-wide list
# references packages that do not exist in this tree.

define Target/Description
	ZTE ZX279133 subtarget (SK-D840N): UBIFS direct-root firmware.
endef