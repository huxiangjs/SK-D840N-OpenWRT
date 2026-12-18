# Skyworth SK-D840N

English | [中文](sk-d840n_zh.md)

OpenWrt firmware product page for the Skyworth SK-D840N (10G PON ONU, repurposed as a router).

> **Status:** the source-based OpenWrt firmware build is complete and fully
> verified on real hardware (routing, dual-stack IPv6, USB 3.0 storage, LuCI
> web UI, LEDs, factory reset). The first release with the new
> bootloader/partition layout is available — get the latest from the
> Releases page.

## Hardware

| Component | Detail |
|---|---|
| SoC | ZTE ZX279133, 2× Cortex-A53 @ 1 GHz (AArch64) |
| Memory | DDR3 512 MiB |
| Storage | SPI-NAND 256 MiB (GD5F2GM7UE, page 2048 / OOB 128 / eraseblock 128 KiB) |
| Network | 1× 2.5GbE (RTL8221B/RTL8226, port 1) + 3× 1GbE (built-in GEPHY, ports 2–4) |
| USB | USB 2.0 + USB 3.0 (dual xHCI) |
| Wi-Fi | none (non-Wi-Fi board variant) |
| Optical | 10G PON interface present on the PCB; **not used** by this firmware |
| Serial | UART console, 115200 8N1 |

![PCB](../images/PCB.JPG)

### Verified hardware versions

|   V2024 |  V2025  |
| :-----: | :-----: |
| ![VERSION_2024](../images/VERSION_2024.JPG) | ![VERSION_2025](../images/VERSION_2025.JPG) |

### List of components

|         |  TYPE1  | TYPE2 |
| :-----: | :-----: | :-----: |
| SoC | ![SoC](../images/SoC.png) |    |
| DDR | ![DDR_TYPE1](../images/DDR_TYPE1.JPG) | ![DDR_TYPE2](../images/DDR_TYPE2.JPG) |
| ETH PHY | ![PHY_2.5G](../images/PHY_2.5G.JPG) |    |
| FLASH | ![NAND_FLASH](../images/NAND_FLASH.JPG) |    |

### Ports

| Physical port | PHY | Role in this firmware |
|:---:|---|---|
| 1 (2.5G) | RTL8221B/RTL8226, 2.5GBASE-X | WAN |
| 2 (1000M) | built-in GEPHY | LAN |
| 3 (1000M) | built-in GEPHY | LAN |
| 4 (1000M) | built-in GEPHY | LAN |

LAN ports form the `br-lan` bridge (default `192.168.1.1/24`, DHCP server).

### Serial console

Connect at 115200 baud, 8N1, no flow control.

![Serial port](../images/Serial_Port.png)

## Boot chain and partitions

Boot chain (see [ZX279133-Bootloader](https://github.com/huxiangjs/ZX279133-Bootloader)):

```
boot0 → SPL → BL31 (TF-A, EL3) → U-Boot proper (EL2) → kernel (booti, raw arm64 Image)
```

The kernel comes from [ZX279133-Linux-Kernel](https://github.com/huxiangjs/ZX279133-Linux-Kernel)
and is built together with the OpenWrt tree in this repository.

### MTD partition table (SPI-NAND, 256 MiB)

| Partition | Offset | Size | Content |
|---|---|---|---|
| `boot` | `0x00000000` | 2 MiB | `bootloader.bin` (includes the 32 KiB NAND env slot at `0x1c0000`) |
| `kernel` | `0x00200000` | 32 MiB | raw arm64 `Image` |
| `dtb` | `0x02200000` | 1 MiB | board device tree (`sk-d840n.dtb`) |
| `ubi` | `0x02300000` | 221 MiB | UBIFS rootfs — single UBI volume `rootfs` mounted directly as `/` |

Kernel command line (built into the U-Boot default environment):

```
console=ttyAMA0,115200n8 rw root=ubi0:rootfs rootfstype=ubifs ubi.mtd=ubi
```

U-Boot appends `mtdparts=` and `ethaddr=` (one MAC per port) on every boot.
Flashing `bootloader.bin` resets the env slot, so a freshly flashed board
always boots with the built-in production defaults.

## Flashing

Firmware artifacts per release of this repository: `kernel` (raw `Image`),
`dtb` (`sk-d840n.dtb`), `rootfs` (ubinized UBIFS image). The bootloader is
released separately by the ZX279133-Bootloader project.

⚠️ **Never cut power during flashing.**
⚠️ **The `ubi` partition must be fully erased before writing a new rootfs
image** — leftover old blocks (stale UBI `image_seq` counters) break UBI
attach and cause a boot panic loop. The web updater and `mtd erase ubi` both
erase the whole partition.

### Method A — web updater (recommended)

U-Boot carries a built-in HTTP server with a browser UI; no serial console or
host tooling needed.

1. Enter the web updater — any of:
   - **Reset key held** at power-on (recovery mode),
   - kernel boot failure (automatic fallback),
   - `autoport; httpd` at the `ZX279133#` serial prompt.
2. Open `http://192.168.1.1/` from a host on that segment (cable in any port;
   `autoport` picks the one with link, 2.5G fallback included).
3. Pick a file for each partition to flash (`kernel`, `dtb`, `ubi`, …). The
   *full erase* checkbox turns on automatically with each file — keep it on.
   Multiple partitions flash sequentially and the board resets once after the
   last one.
4. After the reset, the board boots the new firmware.

### Method B — U-Boot + TFTP (serial console)

```sh
# network setup (host TFTP server example: 192.168.1.2)
ZX279133# setenv ipaddr 192.168.1.1
ZX279133# setenv serverip 192.168.1.2
ZX279133# autoport                        # pick the port with link

# kernel
ZX279133# tftpboot 0x88000000 Image
ZX279133# mtd erase kernel
ZX279133# mtd write kernel 0x88000000

# dtb
ZX279133# tftpboot 0x88000000 sk-d840n.dtb
ZX279133# mtd erase dtb
ZX279133# mtd write dtb 0x88000000

# rootfs (mtd erase wipes the whole ubi partition — required)
ZX279133# tftpboot 0x88000000 rootfs.ubinized
ZX279133# mtd erase ubi
ZX279133# mtd write ubi 0x88000000

ZX279133# reset
```

For large transfers, `setenv tftpwindowsize 8` gives ~5–6× throughput with an
RFC 7440-capable server (the bootloader repo ships `tools/tftp_server_rfc7440.py`).

### First install on a board running vendor firmware

The vendor U-Boot has no web updater. Install `bootloader.bin` (2 MiB) to the
`boot` partition first — via a hardware SPI-NAND programmer, or from the
vendor U-Boot prompt with `tftpboot` + NAND write commands. See the
[ZX279133-Bootloader README](https://github.com/huxiangjs/ZX279133-Bootloader)
for the exact procedure. After that, Methods A/B above apply.

## First boot

- LAN ports (2–4): `http://192.168.1.1` — set the root password on first
  login; SSH: `ssh root@192.168.1.1` afterwards.
- WAN port (1, 2.5G): DHCP client by default.

## Performance

Bench-measured with the stock firmware (CPU at 1 GHz, MTU 1500, iperf3).
Topology: WAN (port 1, 2.5G) to an upstream dual-stack router; LAN (port 2,
1G) to a test host; USB storage via external SSDs.

### Routing throughput

| Scenario | Throughput |
|---|---|
| Bridged LAN (ports 2–4, 1G) | 936 / 934 Mbps (TX / RX) — 1G line rate |
| WAN 2.5G direct (no NAT) | ~1.16 Gbps TX / ~2.1 Gbps RX |
| NAT, single flow (1G LAN → 2.5G WAN) | ~540 Mbps |
| NAT, multi-flow | ~940 Mbps — 1G LAN line rate |

Routing throughput is bounded by packet processing on the two Cortex-A53
cores: single-flow NAT is single-core bound, and the 2.5G port itself
negotiates 2500 Mbps full duplex. Hardware flow offload is a planned
improvement.

### USB storage

| Interface | Sequential write | Sequential read |
|---|---|---|
| USB 3.0 (SuperSpeed, SSD, ext4) | ~245 MB/s | ~335 MB/s |
| USB 2.0 (High-Speed, SSD, ext4) | ~40 MB/s | ~40 MB/s |

The USB 3.0 path runs Bulk-Only Transport (the controller does not expose
UAS streams); the USB 2.0 path negotiates UAS (~67% of the 480 Mbps
theoretical). Sustained writes show no cache cliff (8 GB test).

### IPv6

LAN clients get SLAAC + DHCPv6 (prefix delegation from the upstream
router); Internet `ping6` ~13 ms.

## Legacy releases (incompatible)

Releases before the source-based rebuild used the **vendor 4.19 kernel +
JFFS2 rootfs** flashed with the **vendor U-Boot** (different partition layout,
different boot chain). They must not be mixed with the new bootloader. They
are kept for reference/rollback only.

## Demo

Demo video (legacy firmware): [Bilibili](https://www.bilibili.com/video/BV1EMbR6tEZ7)

Demo video (new firmware): [Bilibili](https://www.bilibili.com/video/BV1zNUvziEpZ)