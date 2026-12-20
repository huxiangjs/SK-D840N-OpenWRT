# SK-D840N-OpenWRT

[English](README.md) | 中文

[![Build](https://github.com/huxiangjs/SK-D840N-OpenWRT/actions/workflows/build.yml/badge.svg)](https://github.com/huxiangjs/SK-D840N-OpenWRT/actions/workflows/build.yml)

SK-D840N（中兴 ZX279133）的 OpenWrt 固件，源码化构建：vendored OpenWrt 25.12
+ zx279133 Linux 内核。

> **状态**：新引导/分区布局的首个 release 已发布，请到 Releases 页取最新。
> 旧版 release（厂商内核 + JFFS2 固件）仍保留，但与新布局**不兼容**——
> 见下方「固件」说明。

## 功能特性

- 路由固件：1× 2.5GbE WAN + 3× 1GbE LAN（桥接）、NAT、防火墙（fw4/nftables）
- LuCI 网页界面（英文 + 中文）；DHCPv4/DHCPv6 + RA（odhcpd）
- IPv4 + IPv6 双栈开箱即用（上游路由器 DHCPv6-PD）
- PPPoE 拨号，LuCI 中可选
- USB 3.0 存储（双 xHCI；SuperSpeed 与 Hi-Speed 路径均已验证）
- USB WiFi 6（AIC8800D80 USB dongle；驱动与固件已内置镜像）
- UBIFS 双卷 overlay：配置持久化 + 干净的恢复出厂
- 通过配套引导烧写（U-Boot web updater / TFTP）

## 支持的设备

| 设备 | SoC | 状态 | 产品文档 |
|---|---|---|---|
| SK-D840N | ZX279133 | 已板载验证 | [docs/sk-d840n_zh.md](docs/sk-d840n_zh.md) |
| SK-D847N | — | 规划中 | — |

## 仓库结构

- `openwrt/` — vendored OpenWrt 源码树 + zx279133 板级 target
  （溯源见 [VENDORS_zh.md](VENDORS_zh.md)）
- `config/` — 种子构建配置（内核 git pin + rootfs 包集）
- `docs/` — 按产品拆分的文档（硬件、引导链、刷机）
- `images/` — 产品图片

## 编译

编译环境：Ubuntu 22.04 x86_64（与 CI 相同系统；参考构建为 12 核 / 8 GB
内存主机）。主机只提供构建工具——交叉工具链（GCC 14.3.0，musl）与 7.3.8
内核均由 OpenWrt 从源码自行构建，主机编译器版本无关紧要。全量构建树约
占 11 GB（`dl/` ~0.5 GB + `build_dir/` ~10 GB + `staging_dir/` ~0.9 GB）。

前置：64 位 Linux 主机 + OpenWrt 常规构建依赖包
（`build-essential clang flex bison g++ gawk gcc-multilib g++-multilib gettext
git libncurses5-dev libssl-dev python3-distutils python3-setuptools rsync unzip
zlib1g-dev file wget time zstd libelf-dev`）。

1. 种子配置 + 安装 feeds：

   ```sh
   cp config/sk-d840n.config openwrt/.config
   cd openwrt
   ./scripts/feeds update -a
   ./scripts/feeds install -a
   make defconfig
   ```

2. 全量构建（工具链 + 内核 + 软件包 + 镜像）：

   ```sh
   make -j"$(nproc)"
   ```

   内核按种子配置中的 pin（`CONFIG_KERNEL_GIT_REF`）从 git 拉取，首次构建
   下载约 10 分钟；冷启动全量构建需数小时，增量重建快得多。

3. 三个烧写文件在 `openwrt/bin/targets/zte/zx279133/`：

   | 构建产物 | 发布名 | 烧写位置 |
   |---|---|---|
   | `openwrt-zte-zx279133-skyworth_sk_d840n-kernel.bin` | `Image` | kernel 分区 @ 0x200000 |
   | `openwrt-zte-zx279133-skyworth_sk_d840n-dtb` | `sk-d840n.dtb` | dtb 分区 @ 0x2200000 |
   | `openwrt-zte-zx279133-skyworth_sk_d840n-rootfs.ubinized` | `rootfs.ubinized` | ubi 分区 @ 0x2300000（须先整分区擦除） |

## 相关仓库

- [ZX279133-Bootloader](https://github.com/huxiangjs/ZX279133-Bootloader) —
  引导（boot0/SPL/TF-A/U-Boot），单独发布
- [ZX279133-Linux-Kernel](https://github.com/huxiangjs/ZX279133-Linux-Kernel) —
  Linux 内核源码，随 OpenWrt 源码树一起编译

## 固件

下载：[Releases](https://github.com/huxiangjs/SK-D840N-OpenWRT/releases)

> **注意**：`v2.0` 及之前的 release 为**旧方案**产物（厂商 4.19 内核 +
> JFFS2 根文件系统，用厂商 U-Boot 烧写），与新引导/分区布局**不兼容**，
> 严禁混刷。新布局的首个 release 已发布，请到 Releases 页取最新。

演示视频（旧版固件）：[Bilibili 视频](https://www.bilibili.com/video/BV1EMbR6tEZ7)

演示视频（新版固件）：[Bilibili 视频](https://www.bilibili.com/video/BV1zNUvziEpZ)

## 致谢

本工程建立在以下社区工作之上：

- [OpenWrt](https://openwrt.org/) —— 上游构建树与软件包
  （v25.12.6，vendored 于 `openwrt/`）
- [fxfall/ZWRT](https://github.com/fxfall/ZWRT) —— 面向 ZX279133/ZX279132
  路由器与 10G PON ONU 的统一 ImmortalWrt；本工程内核由其 patch 系列构建，
  另为内核 config 分片、构建系统修复、板级 DTS 参考与 xHCI 控制器 hook 的来源
- [cnjn/ImmortalWrt](https://github.com/cnjn/ImmortalWrt) —— ZTE SR1010 的
  ImmortalWrt；共享 `target/linux/zte` 血缘
- [cnjn/linux-mainline-zte-zxslc-sr1010](https://github.com/cnjn/linux-mainline-zte-zxslc-sr1010) ——
  该 SoC 系列的主线化内核工作；U-Boot 开发工作中驱动参考了其源码
- [cnjn/zx279133_npu](https://github.com/cnjn/zx279133_npu) ——
  该平台的逆向工程工具与文档：NAND flash 分区、NPU（网络处理器）
  微码与寄存器参考
- [woodnaonly/zx279133-ponwrt-build](https://github.com/woodnaonly/zx279133-ponwrt-build) ——
  同款硬件的 ImmortalWrt 固件与逆向文档
- [pbs05/ponwrt](https://github.com/pbs05/ponwrt) —— PON 构建模式与用户态参考
- [ronnyf/AIC8800-Linux-Driver](https://github.com/ronnyf/AIC8800-Linux-Driver) ——
  AIC8800D80 USB WiFi 6 Linux 驱动与固件，用于可选的 USB WiFi dongle
  （out-of-tree 厂商驱动，固定 commit；`aic8800-firmware` 的固件 blob
  逐字节复制自同一来源）
- [Linux 内核](https://www.kernel.org/)（vanilla 7.3.8 基底）

## 许可证

GPL-2.0 — 见 [LICENSE](LICENSE)。