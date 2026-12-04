# CHANGELOG

## v2026.11.21 —— 本机解锁成功

### 结果
- SS0 `0x57160100 → 0x88888888`、SS1 `0x6 → 0x8`，FLR 后存活，交接成功
- `ssdiag 0.8.5`：`VERDICT [ampere]: UNLOCKED` + `CANARY: intact`
- 实测 FP16（FP32 累加）4096³：**16.4–17.8 → 27.0–31.0 TFLOPS（约 1.72×）**

### 根因（关键发现）
- 早期失败：EFI 事务成功但进系统即掉锁（`CANARY: cleared + SS gone`）
- 原因：**MUXless Optimus + 默认 RTD3** → Windows 启动阶段给独显断电 → AON 复位
- 修复：`EnableRuntimePowerManagement = 0` + PCIe ASPM 关闭

### 新增
- 内置 512 MB ESP 型分区 + `RTX30 UNLOCK` 启动项（v2.1.12-rc4，GA10x 布局）
- 监控任务 `RTX30-Unlock-Check`：每 3 分钟自检，掉锁弹框（默认“否”，15 分钟去重）
- 工具包 `RTX30解锁工具包-v1.0-20261121.zip`（45 项）
- 文档：`07-本机部署说明/使用说明.txt`、`08-工具包/支持设备.md`

### 变更
- 监控从“常驻进程 + 互斥量”改为“计划任务定时单次执行”（稳定性）
- 探测加预热与频率校验（`< 800 MHz` 的样本丢弃）
- `run-ssdiag.ps1` 改为多路径回退，不再写死单一位置
- 使用说明里的分区号改为“按 512MB/ESP 型识别，分区号会变”

### 废弃
- `00-说明/操作手册.md`（craftingmod + usbstick 方案）
- `03-U盘镜像/`、`05-免U盘解锁/`（历史归档，不再维护）

---

## v2026.11.16 —— 资料归档

- 收录 nv-uefi-unlocker v2.1.8、usbstick、dlssg_for_sm86 v0.4.1、craftingmod 免U盘方案
- 15 项 SHA256 校验清单
- 建立 Gitea 仓库 lonix/NV-Unlock 与 Release