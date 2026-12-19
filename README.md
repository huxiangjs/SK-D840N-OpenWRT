# SK-D840N-OpenWRT

English | [中文](README_zh.md)

[![Build](https://github.com/huxiangjs/SK-D840N-OpenWRT/actions/workflows/build.yml/badge.svg)](https://github.com/huxiangjs/SK-D840N-OpenWRT/actions/workflows/build.yml)

OpenWrt firmware for the SK-D840N (ZTE ZX279133), built from source:
vendored OpenWrt 25.12 + the zx279133 Linux kernel.

> **Status:** the first release with the new bootloader/partition layout is
> available — get the latest from the Releases page. Legacy releases (vendor
> kernel + JFFS2 firmware) remain available but are **incompatible** with the
> new layout — see the note under Firmware.

## Features

- Router firmware: 1× 2.5GbE WAN + 3× 1GbE LAN (bridged), NAT, firewall
  (fw4/nftables)
- LuCI web interface (English + 中文); DHCPv4/DHCPv6 + RA (odhcpd)
- IPv4 + IPv6 dual-stack out of the box (DHCPv6-PD from the upstream router)
- PPPoE dialing, selectable in LuCI
- USB 3.0 mass storage (dual xHCI; SuperSpeed and Hi-Speed paths verified)
- USB WiFi 6 (AIC8800D80 dongle; driver + firmware bundled in the image)
- UBIFS dual-volume overlay: persistent settings + clean factory reset
- Flashed through the companion bootloader (U-Boot web updater / TFTP)

## Supported devices

| Device | SoC | Status | Product doc |
|---|---|---|---|
| SK-D840N | ZX279133 | board-verified | [docs/sk-d840n.md](docs/sk-d840n.md) |
| SK-D847N | — | planned | — |

## Repository layout

- `openwrt/` — vendored OpenWrt source tree + the zx279133 board target
  (provenance: [VENDORS.md](VENDORS.md))
- `config/` — seed build configuration (kernel git pin + rootfs package set)
- `docs/` — per-product documentation (hardware, boot chain, flashing)
- `images/` — product photos

## Building

Build environment: Ubuntu 22.04 x86_64 — the same OS the CI builds on;
reference builds used a 12-core host with 8 GB of RAM. The host only provides
build tools: the cross toolchain (GCC 14.3.0, musl) and the 7.3.8 kernel are
built from source by OpenWrt itself, so the host compiler version is not
significant. A full build tree occupies roughly 11 GB (`dl/` ~0.5 GB +
`build_dir/` ~10 GB + `staging_dir/` ~0.9 GB).

Prerequisites: a 64-bit Linux host with the usual OpenWrt build packages
(`build-essential clang flex bison g++ gawk gcc-multilib g++-multilib gettext
git libncurses5-dev libssl-dev python3-distutils python3-setuptools rsync unzip
zlib1g-dev file wget time zstd libelf-dev`).

1. Seed the configuration and install the feeds:

   ```sh
   cp config/sk-d840n.config openwrt/.config
   cd openwrt
   ./scripts/feeds update -a
   ./scripts/feeds install -a
   make defconfig
   ```

2. Build everything (toolchain + kernel + packages + images):

   ```sh
   make -j"$(nproc)"
   ```

   The kernel is fetched from the pinned commit in the seed config
   (`CONFIG_KERNEL_GIT_REF`); the first run downloads it (~10 min). A cold
   full build takes a few hours; incremental rebuilds are much faster.

3. The three flash files land in `openwrt/bin/targets/zte/zx279133/`:

   | Built file | Release name | Flash target |
   |---|---|---|
   | `openwrt-zte-zx279133-skyworth_sk_d840n-kernel.bin` | `Image` | kernel partition @ 0x200000 |
   | `openwrt-zte-zx279133-skyworth_sk_d840n-dtb` | `sk-d840n.dtb` | dtb partition @ 0x2200000 |
   | `openwrt-zte-zx279133-skyworth_sk_d840n-rootfs.ubinized` | `rootfs.ubinized` | ubi partition @ 0x2300000 (full erase first) |

## Related repositories

- [ZX279133-Bootloader](https://github.com/huxiangjs/ZX279133-Bootloader) —
  bootloader (boot0/SPL/TF-A/U-Boot), released separately
- [ZX279133-Linux-Kernel](https://github.com/huxiangjs/ZX279133-Linux-Kernel) —
  Linux kernel source, built together with the OpenWrt tree

## Firmware

Download: [Releases](https://github.com/huxiangjs/SK-D840N-OpenWRT/releases)

> **Note:** Releases up to `v2.0` were built with the **legacy** method
> (vendor 4.19 kernel + JFFS2 rootfs, flashed with the vendor U-Boot). They
> are **incompatible** with the new bootloader/partition layout and must not
> be mixed-flashed. The first release with the new layout is available —
> download the latest from the Releases page above.

Demo video (legacy firmware): [Bilibili video](https://www.bilibili.com/video/BV1EMbR6tEZ7)

Demo video (new firmware): [Bilibili video](https://www.bilibili.com/video/BV1zNUvziEpZ)

## Acknowledgments

This project builds upon the following community work:

- [OpenWrt](https://openwrt.org/) — upstream build system and packages
  (v25.12.6, vendored in `openwrt/`)
- [fxfall/ZWRT](https://github.com/fxfall/ZWRT) — unified ImmortalWrt for
  ZX279133/ZX279132 routers and 10G PON ONUs; its patch series is what
  this project's kernel is built from, and it is also the source of the
  kernel config fragments, build-system fixes, board DTS reference, and
  the xHCI controller hooks
- [cnjn/ImmortalWrt](https://github.com/cnjn/ImmortalWrt) — ImmortalWrt for
  ZTE SR1010; shares the `target/linux/zte` lineage
- [cnjn/linux-mainline-zte-zxslc-sr1010](https://github.com/cnjn/linux-mainline-zte-zxslc-sr1010) —
  mainline kernel effort for this SoC family; the U-Boot development work
  referenced its driver source code
- [cnjn/zx279133_npu](https://github.com/cnjn/zx279133_npu) —
  reverse-engineering toolkit and documentation for this platform: NAND
  flash layout, NPU (network processor) microcode, and register references
- [woodnaonly/zx279133-ponwrt-build](https://github.com/woodnaonly/zx279133-ponwrt-build) —
  ImmortalWrt firmware and reverse-engineering documentation for the same
  hardware
- [pbs05/ponwrt](https://github.com/pbs05/ponwrt) — PON build-mode and
  userspace reference
- [ronnyf/AIC8800-Linux-Driver](https://github.com/ronnyf/AIC8800-Linux-Driver) —
  AIC8800D80 USB WiFi 6 Linux driver and firmware for the optional USB WiFi
  dongle (out-of-tree vendor driver at a pinned commit; the `aic8800-firmware`
  blobs are copied byte-identical from the same source)
- the [Linux kernel](https://www.kernel.org/) (vanilla 7.3.8 base)

## License

GPL-2.0 — see [LICENSE](LICENSE).