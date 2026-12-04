RTX30 解锁工具包（v1.0 / 2026-11-21）
====================================

这是 nv-uefi-unlocker v2.1.12-rc4 的“本机部署封装”：把安装、验证、监控、
回滚做成了双击即用的 cmd，配合一份完整的部署说明和设备支持文档。

适用：RTX 20/30/40 系（含笔记本），UEFI + Secure Boot 关闭 + GPT 系统盘。
不适用：RTX 50 系、专业卡、Pascal 及更早。详见 文档/支持设备.md。

--------------------------------------------------------------
一、安装（三步）
--------------------------------------------------------------

0. 前置检查
   - Secure Boot 关闭（msinfo32 看“安全启动状态”）
   - 系统盘 GPT（Get-Disk 看 PartitionStyle）
   - C: 至少 600 MB 可收缩空间
   - 不是 BitLocker 加密盘（或已导出恢复密钥）

1. 准备布局
   用上游 make-usbroot 生成 GA10x 布局（本包不含固件资产，需自备 610.43.03 输入）：
     .\make-usbroot.ps1 -Family 30 -Out <空目录> -Work <放两个 .tar.xz/.zst 的目录>
   产出的目录应含：BOOTX64.EFI、EFI\BOOT\BOOTX64.EFI、booter_load_ga102.bin、
   gsp_boot_ga102.bin、gsp_boot_desc_ga102.bin、fwimage_ga102.bin、
   fwsignature_ga102.bin、scrubber_ad10x.bin、v67-ga102-four-plm.bin

2. 安装到内置隐藏分区
   把布局目录改名为 rc4root 放到 D:\NV-Unlock-发布\，然后双击：
     脚本\安装-rc4.cmd
   它会：缩 C: 512 MB → 建 ESP 型 FAT32 分区 → 拷贝 → 建 RTX30 UNLOCK 启动项排第一

3. 冷启动一次
   关机 → 开机 → 出现 PRESS SPACE or ENTER 时按空格/回车 → 等它跑完进系统

--------------------------------------------------------------
二、笔记本必做：关 RTD3
--------------------------------------------------------------

MUXless（无独显直连）的笔记本，默认 RTD3 会在 Windows 启动阶段给独显断电，
直接把解锁清掉（ssdiag 会显示 CANARY: cleared + SS gone）。

双击 脚本\关RTD3.cmd（管理员），它会：
  - EnableRuntimePowerManagement = 0
  - PCIe ASPM 交流/直流都设为关闭
然后重新冷启动一次。

验证：双击 脚本\看状态-ssdiag.cmd，应看到
  VERDICT [ampere]: UNLOCKED (override values live)
  CANARY: intact + SS live - no reset

--------------------------------------------------------------
三、验证与监控
--------------------------------------------------------------

  脚本\测速.cmd            跑 FP16 GEMM，输出 TFLOPS
                           解锁约 29+，锁定约 17（本机 3060 Laptop 参照值）
  脚本\安装实时监控.cmd    注册计划任务 RTX30-Unlock-Check，每 3 分钟自检
                           掉锁会弹框问是否重启（默认按钮“否”）
  脚本\设自动执行.cmd      放 i_know_what_i_am_doing.txt，开机 5 秒自动解锁
  脚本\关睡眠休眠.cmd      关闭睡眠/休眠/合盖睡眠（可选，避免掉锁）

日志：D:\NV-Unlock-发布\watch.log

--------------------------------------------------------------
四、卸载 / 恢复
--------------------------------------------------------------

  脚本\移除实时监控.cmd    删监控任务
  脚本\恢复睡眠休眠.cmd    恢复默认电源行为
  脚本\回滚2.cmd           删启动项 + 删 512MB 分区 + C: 扩容（精确回滚）

恢复 RTD3：把 EnableRuntimePowerManagement 改回 1（或删除该值），
并把 PCIe 链接状态电源管理调回“中等省电/最大省电”。

注意：不要用旧工具里的 remove-internal.ps1，它会把我们的启动项误判成
Windows Boot Manager 而拒绝删除。

--------------------------------------------------------------
五、目录结构
--------------------------------------------------------------

  脚本\   全部 cmd 与 ps1（双击 cmd 即用；ps1 由 cmd 提权调用）
  工具\   ssdiag-0.8.5.exe（官方状态读取，需提权）
  文档\   使用说明.txt（本机实测全过程）、支持设备.md（能用在哪些机器）

--------------------------------------------------------------
六、许可
--------------------------------------------------------------

底层 EFI 与资产来自 nv-uefi-unlocker（GPL-2.0）。
本包内的 cmd/ps1 是本机适配脚本，按 GPL-2.0 提供。
NVIDIA 固件资产版权归 NVIDIA，不随本包分发。

--------------------------------------------------------------
七、路径依赖（重要）
--------------------------------------------------------------

本包内的 ps1 是为本机定制的，含两类写死的路径：

  D:\NV-Unlock-发布\       工作目录（ssdiag、cuda-dlls、watch.log、rc4root）
  C:\ProgramData\rtx30\     脚本安装目录（cmd 从这里提权调用 ps1）

因此：
  1. 解压后请放在 D:\NV-Unlock-发布\ 下（或自己批量替换脚本里的路径）
  2. 先把 脚本\*.ps1 复制到 C:\ProgramData\rtx30\，cmd 才能跑起来
  3. ssdiag-0.8.5.exe 放在 D:\NV-Unlock-发布\ 或脚本同目录（run-ssdiag.ps1 会依次尝试）
  4. cuda-dlls\ 需要 pip install nvidia-cublas-cu12 nvidia-cuda-runtime-cu12 后从 site-packages 拷出 cublas64_12.dll / cublasLt64_12.dll / cudart64_12.dll
