# SPDX-License-Identifier: GPL-2.0-only
include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/image.mk

# Linux 7.3's dtc no longer implements this legacy graph check.
DTC_FLAGS := $(filter-out -Wno-graph_child_address,$(DTC_FLAGS))

define Device/Default
  PROFILES := Default
  KERNEL_NAME := Image
  DEVICE_DTS_DIR := $(DTS_DIR)/zte
  IMAGES :=
endef

-include $(sort $(wildcard $(TOPDIR)/target/linux/zte/image/boards/*.mk))

$(eval $(call BuildImage))