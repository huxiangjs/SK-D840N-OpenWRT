# SK-D840N-OpenWRT

[English](README.md) | 中文

SK-D840N（中兴 ZX279133）的 OpenWrt 固件，源码化构建：vendored OpenWrt 25.12
+ zx279133 Linux 内核。

> **状态**：源码化重构进行中。旧版 release（厂商内核 + JFFS2 固件）仍保留，
> 但与新引导/分区布局**不兼容**——见下方「固件」说明。

## 支持的设备

| 设备 | SoC | 状态 | 产品文档 |
|---|---|---|---|
| SK-D840N（创维） | ZX279133 | 固件构建进行中 | [docs/sk-d840n_zh.md](docs/sk-d840n_zh.md) |
| SK-D847N（创维） | — | 规划中 | — |

## 仓库结构

- `openwrt/` — vendored OpenWrt 源码树 + zx279133 板级 target
  （溯源见 [VENDORS.md](VENDORS.md)）
- `docs/` — 按产品拆分的文档（硬件、引导链、刷机）
- `images/` — 产品图片

## 相关仓库

- [ZX279133-Bootloader](https://github.com/huxiangjs/ZX279133-Bootloader) —
  引导（boot0/SPL/TF-A/U-Boot），单独发布
- [ZX279133-Linux-Kernel](https://github.com/huxiangjs/ZX279133-Linux-Kernel) —
  Linux 内核源码，随 OpenWrt 源码树一起编译

## 固件

下载：[Releases](https://github.com/huxiangjs/SK-D840N-OpenWRT/releases)

> **注意**：`v2.0` 及之前的 release 为**旧方案**产物（厂商 4.19 内核 +
> JFFS2 根文件系统，用厂商 U-Boot 烧写），与新引导/分区布局**不兼容**，
> 严禁混刷。

演示视频（旧版固件）：[Bilibili 视频](https://www.bilibili.com/video/BV1EMbR6tEZ7)

## 许可证

GPL-2.0 — 见 [LICENSE](LICENSE)。