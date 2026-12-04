# NV-Unlock · NVIDIA GeForce 算力解锁与民间 DLSS 资料包

RTX 20 / 30 / 40 系列 GeForce 的**Tensor 算力解锁**与**民间 DLSS 帧生成**资料归档，
含可用的 UEFI 启动盘镜像与免 U 盘方案。

> 本仓库只放文档、校验值与链接。**固件与二进制在下载区**，不进仓库。

## 三条结论

| 说法 | 实际 |
|---|---|
| "英伟达给显卡上了算力锁" | **属实**。GeForce 上 FP16/BF16/TF32 走 FP32 累加的 Tensor 吞吐被限在 50%，专业卡同硅全速。解锁工具：nv-uefi-unlocker（UEFI 预驱动，不刷 VBIOS，断电复原） |
| "开源项目能解锁视频解码" | **误传**。受限的是 **NVENC 并发编码会话数**（keylase/nvidia-patch）；NVDEC 解码从来没有会话数限制 |
| "RTX 3060 配了 DLSS 5" | **官方不成立**。DLSS 5 于 2026-09-03 上线，RTX 50 独占，后扩展至 RTX 40；20/30 系官方不支持，民间可桥接 |

## 实测平台

| 项 | 值 |
|---|---|
| 机型 | 神舟 NH5x_7xDPx（Clevo 模具，INSYDE BIOS） |
| 显卡 | RTX 3060 Laptop GPU，PCI **0x2520**（GA106M），6 GB |
| 驱动 | 610.62 · VBIOS 94.06.13.00.d7 · Secure Boot 关闭 |
| 兼容性 | 0x2520 是 nv-uefi-unlocker 矩阵中**已验证**的两个 GA106 ID 之一 |

## 资料包内容

| 目录 | 内容 | 大小 |
|---|---|---:|
| `01-工具与发布包` | nv-uefi-unlocker v2.1.8（zip + 解压 + SHA256SUMS） | 3.4 MB |
| `02-固件输入` | make-usbroot 依赖的两个固定输入（已按 SHA256 校验） | 326 MB |
| `03-U盘镜像` | usbstick：8 个文件 + `tx-require-d0.txt`，拷进 FAT32 U 盘根目录即可 | 81 MB |
| `04-DLSS` | dlssg_for_sm86 v0.4.1（RTX 30 原生 DLSS 帧生成） | 299 MB |
| `05-免U盘解锁` | rtx30-unlock EFI + toolkit（内置分区安装） | 136 MB |
| `05-校验值` | 15 个文件 SHA256 | 8 KB |

## 下载

- 目录：<https://lonixbox.xyz/mods/root/nvunlock/>
- 一键包：<https://lonixbox.xyz/mods/root/nvunlock/nvunlock-2026-11-16.tar.gz>（650 MB）

## 怎么用

**只要算力解锁（U 盘）**
1. 把 `03-U盘镜像/usbstick` 里全部文件拷到 FAT32 U 盘根目录；
2. 开机按 F7 选 U 盘，版本屏按**空格或回车**；
3. 完成后自动链回 Windows，日志在 U 盘根目录 `loader.log`；
4. 进系统跑 `ssdiag-x86_64-windows.exe` 验证。

**不想用 U 盘**
见 `05-免U盘解锁/toolkit`：在内置 GPT 盘切 512 MB 隐藏分区，排 UEFI 启动第一位，
每次冷启动自动解锁。需管理员，会缩 C:。

**给游戏加帧生成**
见 `04-DLSS`：`version.dll` + `dlssg_sm86.ini` + `dlssg_sm86\` 放进游戏渲染 exe 同目录。

## 风险

- **无 MUX 的 Optimus 平台**有"EFI 成功、进系统无收益"的反馈，本机即此类；
- 解锁易失：**每次冷启动、睡眠唤醒后需重放**；
- 需关闭 Secure Boot（本机已关）；
- 多人游戏注入 DLSS 有反作弊风险；
- 休眠/唤醒后 dGPU 可能不恢复，表现为 1–2 帧，重启可解。

## 上游与许可

| 项目 | 许可 | 链接 |
|---|---|---|
| nv-uefi-unlocker | GPL-2.0 | https://github.com/physicsdolphin/nv-uefi-unlocker |
| keylase/nvidia-patch | GPL-2.0 | https://github.com/keylase/nvidia-patch |
| dlssg_for_sm86 | GPLv3 | https://github.com/sdli1995/dlssg_for_sm86 |
| rtx30-unlock | GPL-2.0 | https://github.com/craftingmod/rtx30-unlock |
| rtx30-unlock-windows-toolkit | GPL-2.0 | https://github.com/Siselea/rtx30-unlock-windows-toolkit |

NVIDIA 固件资产版权归 NVIDIA，仅作本机自用，不随仓库分发。
