# SK-D840N-OpenWRT

English | [中文](README_zh.md)

**SK-D840N OpenWRT rootfs**

**Feature:**

* AArch64 @ Cortex A53x2 1000MHZ
* DDR3 512MiB
* Nand Flash 256MBytes

![PCB](images/PCB.JPG)

## Information

### Verified hardware version

|   V2024 |  V2025  |
| :-----: | :-----: |
| ![VERSION_2024](images/VERSION_2024.JPG) | ![VERSION_2025](images/VERSION_2025.JPG) |

### List of components

|         |  TYPE1  | TYPE2 |
| :-----: | :-----: | :-----: |
| SoC | ![SoC](images/SoC.png) |    |
| DDR | ![DDR_TYPE1](images/DDR_TYPE1.JPG) | ![DDR_TYPE1](images/DDR_TYPE2.JPG) |
| ETH PHY | ![PHY_2.5G](images/PHY_2.5G.JPG) |    |
| FLASH | ![NAND_FLASH](images/NAND_FLASH.JPG) |    |

### Network support

|          | **eth0** | **eth1** | **eth2** | **eth3** | **wan** | **lan** |
| :------: | :------: | :------: | :------: | :------: | :-----: | :-----: |
| **eth0** |   —      |   ❌     |    ❌    |    ❌    |   ✅    |   ❌    |
| **eth1** |  ❌      |   —      |    ❌    |    ❌    |    ❌   |   ✅    |
| **eth2** |  ❌      |   ❌     |    —     |    ❌    |    ❌   |   ✅    |
| **eth3** |  ❌      |   ❌     |    ❌    |    —     |    ❌   |   ✅    |
| **wan**  |  ✅      |   ❌     |    ❌    |    ❌    |    —    |   ❌    |
| **lan**  |  ❌      |   ✅     |    ✅    |    ✅    |    ❌   |   —     |

### USB support

|       | **name** | **status** | 
| :---: | :------: | :--------: |
| **1** | USB 2.0  |    ✅      |
| **2** | USB 3.0  |    ✅      |

## Quick Start

### Firmware download

[Firmware Release](https://github.com/huxiangjs/SK-D840N-OpenWRT/releases)

> **Note:** Releases up to `v0.x` are built with the **legacy** method (vendor 4.19 kernel + JFFS2 rootfs, flashed with the vendor U-Boot). They are **incompatible** with the new bootloader/partition layout and must not be mixed-flashed. A source-based rebuild (OpenWrt 25.12 + zx279133 mainline-style kernel) is in progress.

Demo video (legacy firmware): [Bilibili video](https://www.bilibili.com/video/BV1EMbR6tEZ7)
