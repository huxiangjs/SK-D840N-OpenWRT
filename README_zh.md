# SK-D840N-OpenWRT

[English](README.md) | 简体中文

**SK-D840N OpenWRT rootfs**

**特性：**

* AArch64 @ Cortex A53x2 1000MHZ
* DDR3 512MiB
* Nand Flash 256MBytes

![PCB](images/PCB.JPG)

## 设备信息

### 已验证的硬件版本

|   V2024 |  V2025  |
| :-----: | :-----: |
| ![VERSION_2024](images/VERSION_2024.JPG) | ![VERSION_2025](images/VERSION_2025.JPG) |

### 元件清单

|         |  TYPE1  | TYPE2 |
| :-----: | :-----: | :-----: |
| SoC | ![SoC](images/SoC.png) |    |
| DDR | ![DDR_TYPE1](images/DDR_TYPE1.JPG) | ![DDR_TYPE1](images/DDR_TYPE2.JPG) |
| ETH PHY | ![PHY_2.5G](images/PHY_2.5G.JPG) |    |
| FLASH | ![NAND_FLASH](images/NAND_FLASH.JPG) |    |

### 网络支持

|          | **eth0** | **eth1** | **eth2** | **eth3** | **wan** | **lan** |
| :------: | :------: | :------: | :------: | :------: | :-----: | :-----: |
| **eth0** |   —      |   ❌     |    ❌    |    ❌    |   ✅    |   ❌    |
| **eth1** |  ❌      |   —      |    ❌    |    ❌    |    ❌   |   ✅    |
| **eth2** |  ❌      |   ❌     |    —     |    ❌    |    ❌   |   ✅    |
| **eth3** |  ❌      |   ❌     |    ❌    |    —     |    ❌   |   ✅    |
| **wan**  |  ✅      |   ❌     |    ❌    |    ❌    |    —    |   ❌    |
| **lan**  |  ❌      |   ✅     |    ✅    |    ✅    |    ❌   |   —     |

### USB 支持

|       | **名称** | **状态** | 
| :---: | :------: | :--------: |
| **1** | USB 2.0  |    ✅      |
| **2** | USB 3.0  |    ✅      |

### rootfs 模板

* 来源：[generic-ext4-rootfs.img.gz](https://downloads.openwrt.org/releases/24.10.8/targets/armsr/armv8/openwrt-24.10.8-armsr-armv8-generic-ext4-rootfs.img.gz)
* 发布页面：[releases](https://downloads.openwrt.org/releases/24.10.8/targets/armsr/armv8/)
* gcc：[gcc-13.3.0-musl.Linux-x86-64.tar.zst](https://downloads.openwrt.org/releases/24.10.8/targets/armsr/armv8/openwrt-toolchain-24.10.8-armsr-armv8_gcc-13.3.0_musl.Linux-x86_64.tar.zst)

## 快速开始

### 固件下载

[固件发布页](https://github.com/huxiangjs/SK-D840N-OpenWRT/releases)

> **注意：** 发布包中已包含刷机所需的全部文件（`boot.bin`、`uImage`、`board.dtb`、`rootfs.jffs2`）以及 TFTP 工具（`tftp.py`、`requirements.txt`）。下方的快速开始命令默认在解压后的发布目录中执行。

### 环境准备

1. 用网线将 SK-D840N 连接到电脑。
2. 将电脑的静态 IP 地址配置为：`192.168.1.40`
3. 启动 TFTP 服务用于传输固件（Python 3.10.12）：
   ```
   python -m pip install -r requirements.txt
   python tftp.py
   ```
4. 以 115200 波特率连接串口。

![串口连接](images/Serial_Port.png)

### 烧写固件

1. 给 SK-D840N 上电后，在串口终端输入 "u"，设备将停留在 U-Boot。
2. 烧写 Bootloader（⚠️ **烧写过程中请勿断开电源！**）
   ```
   tftpboot 0x88000000 192.168.1.40:boot.bin
   nand erase 0x00000000 0x00200000
   nand write 0x88000000 0x00000000 ${filesize}
   ```
3. 烧写内核
   ```
   tftpboot 0x88000000 192.168.1.40:uImage
   nand erase 0x00200000 0x00800000
   nand write 0x88000000 0x00200000 ${filesize}
   ```
4. 烧写 dtb
   ```
   tftpboot 0x88000000 192.168.1.40:board.dtb
   nand erase 0x00a00000 0x00100000
   nand write 0x88000000 0x00a00000 ${filesize}
   ```
5. 迁移 param 分区
   ```
   nand read 0x88000000 0x04800000 0x00400000
   nand erase 0x00b00000 0x00400000
   nand write 0x88000000 0x00b00000 0x00400000
   ```
6. 烧写 rootfs（💡 以后如需重置系统，只需重新烧写该分区即可。）
   ```
   tftpboot 0x88000000 192.168.1.40:rootfs.jffs2
   nand erase 0x00f00000 0x0f100000
   nand write 0x88000000 0x00f00000 ${filesize}
   ```
7. 重启
   ```
   reset
   ```
8. 此时即可通过浏览器或 SSH 登录 OpenWRT。

|     网口    | **名称** |    **浏览器**  |       **SSH**        | 
| :---------: | :------: | :-----------------: | :------------------: |
| **1-2.5G**  |   eth0   |          @DHCP      |       @DHCP          |
| **2-1000M** |   eth1   |  http://192.168.1.1 | ssh root@192.168.1.1 |
| **3-1000M** |   eth2   |  http://192.168.1.1 | ssh root@192.168.1.1 |
| **4-1000M** |   eth3   |  http://192.168.1.1 | ssh root@192.168.1.1 |

演示视频：[Bilibili 视频](https://www.bilibili.com/video/BV1EMbR6tEZ7)

## 手动打包

### 系统环境
```shell
# Ubuntu 22.04
> cat /proc/version
Linux version 6.5.0-35-generic (buildd@lcy02-amd64-079) (x86_64-linux-gnu-gcc-12 (Ubuntu 12.3.0-1ubuntu1~22.04) 12.3.0, GNU ld (GNU Binutils for Ubuntu) 2.38) #35~22.04.1-Ubuntu SMP PREEMPT_DYNAMIC Tue May  7 09:00:52 UTC 2
```

### 获取仓库并初始化
```shell
sudo su
git clone https://github.com/huxiangjs/SK-D840N-OpenWRT.git
cd SK-D840N-OpenWRT
./scripts/gitkeep.sh install
```

### 打包 ramdisk.cpio.lzma
```shell
./scripts/pack_to_ramdisk.sh
```

### 打包 rootfs.jffs2
```shell
./scripts/pack_to_jffs2.sh
```