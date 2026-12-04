## 下载

两个下载源，任选其一：

- **GitHub**：https://github.com/WhiteLonelyzx/NV-Unlock/releases
- **备用（自建）**：https://lonixbox.xyz/mods/root/nvunlock/

> 两处内容一致；GitHub 打不开时走备用。

# NV-Unlock · NVIDIA 显卡解锁工具

面向 NVIDIA 显卡（RTX30 系列等）的解锁工具集，包含 UEFI 解锁器、固件提取工具、CUDA 运行库与 RTX30 工具包。

## 目录结构

```
.
├── rc4/              # rc4 工具与脚本
├── _pkg/             # 打包脚本
├── repo/             # 仓库配置
├── 资料/             # 说明、工具包、诊断
│   ├── 00_说明/
│   ├── 01_工具与发布包/
│   └── 07_诊断/
└── BUILD.md          # 构建与结构说明
```

## 快速开始

1. 打开 `使用说明.txt` 看整体流程
2. 按需运行 `安装.cmd` / `安装-rc4.cmd`
3. 出问题跑 `抓日志.cmd` 收集诊断信息

## 支持设备

见 `支持设备.md`。

## 大文件与中间产物

CUDA 运行库、固件输入包、DLSS 文件等大体积文件不随仓库分发，
具体来源与提取方式见 **Release 页面说明** 和 `BUILD.md`。

## 许可

工具脚本与文档为本项目所有；CUDA 运行库、NVIDIA 驱动等归 NVIDIA 公司所有，仅作研究用途分发。
