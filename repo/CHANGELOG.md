# CHANGELOG

## v2026.11.16

首个归档版本。

- 资料包 `nvunlock` 发布到下载区（96 个文件，1.5 GB 含一键包）
- 收录 nv-uefi-unlocker v2.1.8（稳定版；v2.1.9-rc1 未采用）
- 收录 usbstick（GA10x，80.8 MB，含 `tx-require-d0.txt` 安全闸）
- 收录 dlssg_for_sm86 v0.4.1（88.8 MB，sha256 `72301316…6e14`）
- 收录免 U 盘方案：rtx30-unlock EFI + toolkit + firmware-fetch
- 15 项 SHA256 校验清单
- 文档：资料索引、操作手册、发布记录、会话总结

### 已知限制
- 0x2520 已验证，但无 MUX 平台不保证生效
- 免 U 盘内置安装未在实机执行（会缩 C: 512 MB、改 UEFI 启动顺序）
- DLSS 未安装到任何游戏（本机无 DX12+DLSS 游戏）
