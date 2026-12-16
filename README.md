# SK-D840N-OpenWRT

English | [中文](README_zh.md)

OpenWrt firmware for the Skyworth SK-D840N (ZTE ZX279133), built from source:
vendored OpenWrt 25.12 + the zx279133 Linux kernel.

> **Status:** source-based rebuild in progress. Legacy releases (vendor kernel
> + JFFS2 firmware) remain available but are **incompatible** with the new
> bootloader/partition layout — see the note under Firmware.

## Supported devices

| Device | SoC | Status | Product doc |
|---|---|---|---|
| Skyworth SK-D840N | ZX279133 | firmware build in progress | [docs/sk-d840n.md](docs/sk-d840n.md) |
| Skyworth SK-D847N | — | planned | — |

## Repository layout

- `openwrt/` — vendored OpenWrt source tree + the zx279133 board target
  (provenance: [VENDORS.md](VENDORS.md))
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
> be mixed-flashed.

Demo video (legacy firmware): [Bilibili video](https://www.bilibili.com/video/BV1EMbR6tEZ7)

## License

GPL-2.0 — see [LICENSE](LICENSE).