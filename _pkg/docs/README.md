# NV-Unlock · NVIDIA GeForce 算力解锁与民间 DLSS 资料

RTX 20 / 30 / 40 系列 GeForce 的 **Tensor 算力解锁**与**民间 DLSS 帧生成**资料与工具。

> 本仓库只放文档、校验值与链接。**固件与二进制在下载区**：<https://lonixbox.xyz/mods/root/nvunlock/>

---

## 2026-11-21：本机解锁成功（+72%）

| 项 | 值 |
|---|---|
| 机器 | 神舟 NH5x_7xDPx（Clevo / INSYDE BIOS） |
| 显卡 | RTX 3060 Laptop GPU，10de:2520（GA106M），6 GB |
| 形态 | **MUXless Optimus**（Intel UHD 驱动内屏） |
| 结果 | FP16/FP32 累加 4096³：**16.4–17.8 → 27.0–31.0 TFLOPS（约 1.72×）** |
| 判据 | `ssdiag 0.8.5`：`UNLOCKED` + `CANARY: intact` |

**关键发现：MUXless 笔记本必须关 RTD3。** 默认 `EnableRuntimePowerManagement` 会让
Windows 在启动阶段给独显断电，AON 复位，选择器与金丝雀一起清零 —— 表现就是
“EFI 事务成功、进系统无收益”。关闭 RTD3 + PCIe ASPM 后本机立刻从 ~17 涨到 ~29-31。

详细过程见 [`docs/RTX3060-Laptop-实测.md`](docs/RTX3060-Laptop-实测.md)。

---

## 三条结论

| 说法 | 实际 |
|---|---|
| “英伟达给显卡上了算力锁” | **属实**。GeForce 上 FP16/BF16/TF32 走 FP32 累加的 Tensor 吞吐被限在 50%，专业卡同硅全速 |
| “开源项目能解锁视频解码” | **误传**。受限的是 NVENC 并发编码会话数（keylase/nvidia-patch）；NVDEC 解码从来没有会话数限制 |
| “RTX 3060 配了 DLSS 5” | **官方不成立**。DLSS 5 于 2026-09-03 上线，RTX 50 独占后扩展至 RTX 40；民间可用 dlssg_for_sm86 桥接 |

---

## 支持范围（摘要）

| 系列 | 支持 |
|---|---|
| GTX 16（Turing） | 实验线 |
| RTX 20（Turing） | 全系，Windows 需 GSP-RM |
| RTX 30（Ampere GA10x） | 全系，含笔记本 |
| RTX 40（Ada） | 全系，含笔记本 |
| RTX 50 / GA100 / Pascal | **不支持** |

完整矩阵、笔记本注意事项与前置条件见 [`docs/支持设备.md`](docs/支持设备.md)。

---

## 部署三类文件

1. **内置 512 MB 分区 + `RTX30 UNLOCK` 启动项**（nv-uefi-unlocker v2.1.12-rc4，GA10x 布局）
2. **RTD3 关闭**（`EnableRuntimePowerManagement = 0` + ASPM 关）—— 笔记本成败关键
3. **监控任务** `RTX30-Unlock-Check`：每 3 分钟自检吞吐，掉锁弹框询问重启

## 下载

- 下载区：<https://lonixbox.xyz/mods/root/nvunlock/>
- 工具包：<https://lonixbox.xyz/mods/root/nvunlock/08-工具包/RTX30解锁工具包-v1.0-20261121.zip>
- 部署实录：<https://lonixbox.xyz/mods/root/nvunlock/07-本机部署说明/使用说明.txt>
- 实测数据：[`docs/实测-TFLOPS.csv`](docs/实测-TFLOPS.csv)

## 局限

- 睡眠/休眠（S3/S4）必掉锁 —— 独显断电、AON 复位，物理限制；重启即恢复
- 关 RTD3 后独显常驻供电，续航下降
- 收益取决于负载：贴着功耗墙的负载接近 0 收益
- 不刷 VBIOS、不改系统文件、不装驱动；删分区即完全复原

## 上游与许可

| 项目 | 许可 | 链接 |
|---|---|---|
| nv-uefi-unlocker | GPL-2.0 | https://github.com/physicsdolphin/nv-uefi-unlocker |
| keylase/nvidia-patch | GPL-2.0 | https://github.com/keylase/nvidia-patch |
| dlssg_for_sm86 | GPLv3 | https://github.com/sdli1995/dlssg_for_sm86 |
| craftingmod/rtx30-unlock | GPL-2.0 | https://github.com/craftingmod/rtx30-unlock |
| Siselea/rtx30-unlock-windows-toolkit | GPL-2.0 | https://github.com/Siselea/rtx30-unlock-windows-toolkit |

NVIDIA 固件资产版权归 NVIDIA，不随本仓库分发。