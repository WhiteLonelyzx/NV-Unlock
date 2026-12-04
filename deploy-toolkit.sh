#!/bin/bash
set -e
D="/var/www/html/mods/root/nvunlock/08-工具包"
mkdir -p "$D"
cp "/tmp/RTX30解锁工具包-v1.0-20261121.zip" "$D"/
cp "/tmp/支持设备.md" "$D"/
cp "/var/www/html/mods/root/nvunlock/07-本机部署说明/使用说明.txt" "$D"/
find "$D" -type f -exec chmod 644 {} \;
ls -l "$D"
echo "--- urls ---"
curl -s -o /dev/null -w 'zip     : %{http_code} %{size_download} bytes
' "https://lonixbox.xyz/mods/root/nvunlock/08-%E5%B7%A5%E5%85%B7%E5%8C%85/RTX30%E8%A7%A3%E9%94%81%E5%B7%A5%E5%85%B7%E5%8C%85-v1.0-20261121.zip"
curl -s -o /dev/null -w 'support : %{http_code} %{size_download} bytes
' "https://lonixbox.xyz/mods/root/nvunlock/08-%E5%B7%A5%E5%85%B7%E5%8C%85/%E6%94%AF%E6%8C%81%E8%AE%BE%E5%A4%87.md"
rm -f /tmp/RTX30*.zip /tmp/支持设备.md
