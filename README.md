# SK-D840N-OpenWRT

English | [中文](README_zh.md)

OpenWrt firmware for the Skyworth SK-D840N (ZTE ZX279133), built from source:
vendored OpenWrt 25.12 + the zx279133 Linux kernel.

> **Status:** the source-based rebuild is complete and fully verified on real
> hardware — routing/NAT, dual-stack IPv6, PPPoE, USB 3.0 storage, LuCI web
> UI, LEDs, factory reset. The first release with the new
> bootloader/partition layout is in preparation. Legacy releases (vendor
> kernel + JFFS2 firmware) remain available but are **incompatible** with the
> new layout — see the note under Firmware.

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
| Skyworth SK-D840N | ZX279133 | board-verified; first release pending | [docs/sk-d840n.md](docs/sk-d840n.md) |
| Skyworth SK-D847N | — | planned | — |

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

## License

GPL-2.0 — see [LICENSE](LICENSE).