# Skyworth SK-D840N

[English](sk-d840n.md) | 中文

SK-D840N（10G PON ONU，本项目将其用作路由器）的 OpenWrt 固件产品页。

> **状态**：源码化 OpenWrt 固件构建已完成，并在实机上全面验证（路由、
> IPv6 双栈、USB 3.0 存储、LuCI 网页界面、LED、恢复出厂）。新引导/分区
> 布局的首个 release 已发布，请到 Releases 页取最新。

## 硬件

| 部件 | 规格 |
|---|---|
| SoC | 中兴 ZX279133，2× Cortex-A53 @ 1 GHz（AArch64） |
| 内存 | DDR3 512 MiB |
| 存储 | SPI-NAND 256 MiB（GD5F2GM7UE，page 2048 / OOB 128 / 块 128 KiB） |
| 网络 | 1× 2.5GbE（RTL8221B/RTL8226，口 1）+ 3× 1GbE（内置 GEPHY，口 2–4） |
| USB | USB 2.0 + USB 3.0（双 xHCI） |
| Wi-Fi | 无（本板为无 Wi-Fi 版本） |
| 光口 | PCB 上有 10G PON 光口；本固件**不使用** |
| 串口 | UART 控制台，115200 8N1 |

![PCB](../images/PCB.JPG)

### 已验证的硬件版本

|   V2024 |  V2025  |
| :-----: | :-----: |
| ![VERSION_2024](../images/VERSION_2024.JPG) | ![VERSION_2025](../images/VERSION_2025.JPG) |

### 元件清单

|         |  TYPE1  | TYPE2 |
| :-----: | :-----: | :-----: |
| SoC | ![SoC](../images/SoC.png) |    |
| DDR | ![DDR_TYPE1](../images/DDR_TYPE1.JPG) | ![DDR_TYPE2](../images/DDR_TYPE2.JPG) |
| ETH PHY | ![PHY_2.5G](../images/PHY_2.5G.JPG) |    |
| FLASH | ![NAND_FLASH](../images/NAND_FLASH.JPG) |    |

### 网口

| 物理口 | PHY | 本固件中的角色 |
|:---:|---|---|
| 1（2.5G） | RTL8221B/RTL8226，2.5GBASE-X | WAN |
| 2（1000M） | 内置 GEPHY | LAN |
| 3（1000M） | 内置 GEPHY | LAN |
| 4（1000M） | 内置 GEPHY | LAN |

LAN 口组成 `br-lan` 网桥（默认 `192.168.1.1/24`，DHCP 服务器）。

### 串口控制台

波特率 115200，8N1，无流控。

![串口连接](../images/Serial_Port.png)

## 引导链与分区

引导链（见 [ZX279133-Bootloader](https://github.com/huxiangjs/ZX279133-Bootloader)）：

```
boot0 → SPL → BL31（TF-A，EL3）→ U-Boot proper（EL2）→ 内核（booti，raw arm64 Image）
```

内核来自 [ZX279133-Linux-Kernel](https://github.com/huxiangjs/ZX279133-Linux-Kernel)，
与本仓库的 OpenWrt 源码树一起编译。

### MTD 分区表（SPI-NAND，256 MiB）

| 分区 | 偏移 | 大小 | 内容 |
|---|---|---|---|
| `boot` | `0x00000000` | 2 MiB | `bootloader.bin`（含 `0x1c0000` 处 32 KiB NAND env 槽） |
| `kernel` | `0x00200000` | 32 MiB | raw arm64 `Image` |
| `dtb` | `0x02200000` | 1 MiB | 板级设备树（`sk-d840n.dtb`） |
| `ubi` | `0x02300000` | 221 MiB | UBIFS 根文件系统——单个 UBI 卷 `rootfs` 直接挂为 `/` |

内核命令行（固化在 U-Boot 默认环境中）：

```
console=ttyAMA0,115200n8 rw root=ubi0:rootfs rootfstype=ubifs ubi.mtd=ubi
```

U-Boot 每次启动追加 `mtdparts=` 与 `ethaddr=`（每口一个 MAC）。
烧写 `bootloader.bin` 会重置 env 槽，因此新烧写的板子总是使用内置的生产默认环境。

## 刷机

本仓库每个 release 提供的固件产物：`kernel`（raw `Image`）、`dtb`（`sk-d840n.dtb`）、
`rootfs`（ubinized UBIFS 镜像）。引导由 ZX279133-Bootloader 项目单独发布。

⚠️ **刷机过程中切勿断开电源。**
⚠️ **重写 rootfs 前必须整分区擦除 `ubi` 分区**——残留的旧块（过期的 UBI
`image_seq` 计数）会导致 UBI attach 失败、启动 panic 循环。web 刷机和
`mtd erase ubi` 都会整分区擦除。

### 方式 A——web 刷机（推荐）

U-Boot 内置 HTTP 服务与浏览器界面，无需串口和主机工具。

1. 进入 web 刷机模式，任选其一：
   - 上电/复位时**按住 reset 键**（恢复模式）；
   - 内核启动失败（自动回退）；
   - 串口 `ZX279133#` 下执行 `autoport; httpd`。
2. 在同网段主机上打开 `http://192.168.1.1/`（网线插任意口即可，
   `autoport` 自动选择有链接的口，含 2.5G 口回退）。
3. 为要刷写的分区选择文件（`kernel`、`dtb`、`ubi`……）。选择文件后
   *整分区擦除* 复选框会自动勾选——请保持勾选。多个分区依次刷写，
   最后一个完成后板子自动复位一次。
4. 复位后板子即启动新固件。

### 方式 B——U-Boot + TFTP（串口）

```sh
# 网络设置（主机 TFTP 服务器示例：192.168.1.2）
ZX279133# setenv ipaddr 192.168.1.1
ZX279133# setenv serverip 192.168.1.2
ZX279133# autoport                        # 选择有链接的口

# 内核
ZX279133# tftpboot 0x88000000 Image
ZX279133# mtd erase kernel
ZX279133# mtd write kernel 0x88000000

# dtb
ZX279133# tftpboot 0x88000000 sk-d840n.dtb
ZX279133# mtd erase dtb
ZX279133# mtd write dtb 0x88000000

# rootfs（mtd erase 整分区擦除 ubi——必须这样做）
ZX279133# tftpboot 0x88000000 rootfs.ubinized
ZX279133# mtd erase ubi
ZX279133# mtd write ubi 0x88000000

ZX279133# reset
```

大文件传输可 `setenv tftpwindowsize 8` 提速约 5–6 倍（需服务器支持
RFC 7440；引导仓库自带 `tools/tftp_server_rfc7440.py`）。

### 厂商固件板子的首次安装

厂商 U-Boot 没有 web 刷机。先用硬件 SPI-NAND 编程器，或在厂商 U-Boot
提示符下用 `tftpboot` + NAND 写命令，把 `bootloader.bin`（2 MiB）写入
`boot` 分区。具体步骤见
[ZX279133-Bootloader README](https://github.com/huxiangjs/ZX279133-Bootloader)。
之后即可使用上面的方式 A/B。

## 首次启动

- LAN 口（2–4）：`http://192.168.1.1`——首次登录时设置 root 密码；
  之后可 `ssh root@192.168.1.1`。
- WAN 口（1，2.5G）：默认 DHCP 客户端。

## 性能数据

bench 实测（固件默认状态：CPU 1 GHz、MTU 1500、iperf3）。拓扑：WAN（口 1，
2.5G）接上游双栈路由器；LAN（口 2，1G）接测试主机；USB 存储接外置 SSD。

### 路由吞吐

| 场景 | 实测 |
|---|---|
| 桥接 LAN（口 2–4，1G） | 936 / 934 Mbps（发 / 收）≈ 1G 线速 |
| WAN 2.5G 直连（非 NAT） | 发 ~1.16 Gbps / 收 ~2.1 Gbps |
| NAT 单流（1G LAN → 2.5G WAN） | ~540 Mbps |
| NAT 多流 | ~940 Mbps（1G LAN 口线速） |

路由吞吐受双核 Cortex-A53 的包处理能力限制：单流 NAT 为单核绑定；
2.5G 链路本身协商 2500 Mbps 全双工。硬件流卸载为规划中改进。

### USB 存储

| 接口 | 顺序写 | 顺序读 |
|---|---|---|
| USB 3.0（SuperSpeed，SSD，ext4） | ~245 MB/s | ~335 MB/s |
| USB 2.0（High-Speed，SSD，ext4） | ~40 MB/s | ~40 MB/s |

USB 3.0 路径走 Bulk-Only Transport（该控制器不支持 UAS streams）；
USB 2.0 路径协商到 UAS（约为 480 Mbps 理论带宽的 67%）。持续写无
缓外掉速（8 GB 测试）。

### IPv6

LAN 客户端自动获得 SLAAC + DHCPv6（上游路由器前缀委派）；
互联网 `ping6` ~13 ms。

## 旧版 release（不兼容）

源码化重构之前的 release 使用**厂商 4.19 内核 + JFFS2 根文件系统**，
配合**厂商 U-Boot** 烧写（分区布局、引导链均不同），不可与新引导混刷。
仅留作参考/回退。

## 演示

演示视频（旧版固件）：[Bilibili](https://www.bilibili.com/video/BV1EMbR6tEZ7)

演示视频（新版固件）：[Bilibili](https://www.bilibili.com/video/BV1zNUvziEpZ)