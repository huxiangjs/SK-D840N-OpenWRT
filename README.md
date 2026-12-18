# SK-D840N-OpenWRT

English | [中文](README_zh.md)

[![Build](https://github.com/huxiangjs/SK-D840N-OpenWRT/actions/workflows/build.yml/badge.svg)](https://github.com/huxiangjs/SK-D840N-OpenWRT/actions/workflows/build.yml)

OpenWrt firmware for the SK-D840N (ZTE ZX279133), built from source:
vendored OpenWrt 25.12 + the zx279133 Linux kernel.

> **Status:** the first release with the new bootloader/partition layout
> is in preparation. Legacy releases (vendor kernel + JFFS2 firmware) remain
> available but are **incompatible** with the new layout — see the note
> under Firmware.

## Features

- Router firmware: 1× 2.5GbE WAN + 3× 1GbE LAN (bridged), NAT, firewall
  (fw4/nftables)
- LuCI web interface (English + 中文); DHCPv4/DHCPv6 + RA (odhcpd)
- IPv4 + IPv6 dual-stack out of the box (DHCPv6-PD from the upstream router)
- PPPoE dialing, selectable in LuCI
- USB 3.0 mass storage (dual xHCI; SuperSpeed and Hi-Speed paths verified)
- UBIFS dual-volume overlay: persistent settings + clean factory reset
- Flashed through the companion bootloader (U-Boot web updater / TFTP)

## Supported devices

| Device | SoC | Status | Product doc |
|---|---|---|---|
| SK-D840N | ZX279133 | board-verified; first release pending | [docs/sk-d840n.md](docs/sk-d840n.md) |
| SK-D847N | — | planned | — |

## Repository layout

- `openwrt/` — vendored OpenWrt source tree + the zx279133 board target
  (provenance: [VENDORS.md](VENDORS.md))
- `config/` — seed build configuration (kernel git pin + rootfs package set)
- `docs/` — per-product documentation (hardware, boot chain, flashing)
- `images/` — product photos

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
> be mixed-flashed. The first release with the new layout is in preparation.

Demo video (legacy firmware): [Bilibili video](https://www.bilibili.com/video/BV1EMbR6tEZ7)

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
- the [Linux kernel](https://www.kernel.org/) (vanilla 7.3.8 base)

## License

GPL-2.0 — see [LICENSE](LICENSE).