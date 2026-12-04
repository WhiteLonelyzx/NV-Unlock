#!/bin/bash
set -e
U=/var/www/html/mods/root/nvunlock
mkdir -p "$U/数据" "$U/08-工具包"
# root docs
cp /tmp/upload/README.txt "$U/README.txt"
cp "/tmp/upload/00-先看这里（发布说明）.txt" "$U/00-先看这里（发布说明）.txt"
cp /tmp/upload/CHANGELOG.md "$U/CHANGELOG.md"
cp "/tmp/upload/实测-TFLOPS.csv" "$U/数据/实测-TFLOPS.csv"
# 07
cp /tmp/upload/使用说明.txt "$U/07-本机部署说明/使用说明.txt"
# 08
cp "/tmp/upload/RTX30解锁工具包-v1.0-20261121.zip" "$U/08-工具包/"
cp /tmp/upload/支持设备.md "$U/08-工具包/支持设备.md"
cp /tmp/upload/使用说明.txt "$U/08-工具包/使用说明.txt"
# deprecation header
M="$U/00-说明/操作手册.md"
if ! grep -q "已废弃" "$M"; then
  { printf '> 已废弃（2026-11-21）\n>\n> 本文描述的是 craftingmod + usbstick 方案，已被 07-本机部署说明 中的\n> nv-uefi-unlocker v2.1.12-rc4 内置分区方案取代。保留仅为历史记录。\n\n'; cat "$M"; } > /tmp/op.md
  mv /tmp/op.md "$M"
fi
# checksums
cd "$U"
: > SHA256SUMS
find 07-本机部署说明 08-工具包 数据 -type f -print0 | sort -z | xargs -0 sha256sum >> SHA256SUMS
sha256sum README.txt CHANGELOG.md "00-先看这里（发布说明）.txt" >> SHA256SUMS
find "$U" -type f -exec chmod 644 {} \;
find "$U" -type d -exec chmod 755 {} \;
echo "--- SHA256SUMS ---"
cat SHA256SUMS