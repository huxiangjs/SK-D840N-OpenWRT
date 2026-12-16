# VENDORS.md — 溯源清单

本仓库引入（vendoring）或构建时消费的外部源码登记处。任何引入版本变化时更新此表。
Provenance ledger for all externally sourced code vendored into this repository
or consumed at build time. Update whenever a version changes.

| 组件 Component | 位置 Location | 来源 Source | 版本 Version | Commit | 引入日期 Imported | 备注 Notes |
|---|---|---|---|---|---|---|
| OpenWrt | `openwrt/` | https://github.com/openwrt/openwrt | v25.12.6 | `64900e756efa667774214f9c6b17c113222e01f7` | 2026-12-16 | single commit, source tree without `.git`；单 commit 引入，不含 .git（tag 对象 `22dd0e28`，tag commit `64900e75`，2026-10-18） |
| zte config 分片 + 构建系统修复 | `openwrt/target/linux/generic/config-7.3`、`openwrt/target/linux/zte/zx279133/config-7.3` + 5 处 hunk：`include/{kernel.mk,kernel-defaults.mk,image.mk}`、`toolchain/gcc/Config.version` | https://github.com/fxfall/ZWRT (branch `next`，lineage cnjn/ImmortalWrt) | — | `d3632eae0df4e9673ce3f0bac81cbfb3ad300898` | 2026-12-16 | route B：只移植 config 分片 + 构建系统修复；**不**移植 patches-7.3/files/mkfw/厂商 blob（kernel 仓库为唯一真源）。`generic/kernel-7.3` 自写（值与 kernel 仓库基底 tarball sha256 一致） |
| Linux 内核 | 构建时 git clone（`CONFIG_KERNEL_GIT_CLONE_URI`，`CONFIG_KERNEL_GIT_REF` 钉 commit） | https://github.com/huxiangjs/ZX279133-Linux-Kernel | vanilla 7.3.8 + ZWRT 系列 + 板级修复 | pin 待定（当前 main `1852d53d6aba26e1b023789f06d0e3016df4c082`） | — | 内核唯一真源，不在本仓库内；single source of truth, not vendored here |
| 引导（非本仓库构建） | — | https://github.com/huxiangjs/ZX279133-Bootloader | — | superproject `32dd07679f25e8930d82561e3841aef80cd9a9f0` | — | 单独 release；本仓库文档交叉引用 |