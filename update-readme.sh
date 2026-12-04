#!/bin/bash
set -e
R="/var/www/html/mods/root/nvunlock/README.txt"
if ! grep -q "08-工具包" "$R"; then
  printf '\n\n本机部署实录与工具包\n--------------------\n' >> "$R"
  printf '07-本机部署说明/使用说明.txt   本机（RTX 3060 Laptop）完整部署过程与实测数据\n' >> "$R"
  printf '08-工具包/RTX30解锁工具包-v1.0-20261121.zip   安装/验证/监控/回滚脚本合集\n' >> "$R"
  printf '08-工具包/支持设备.md          哪些显卡/机型支持，前置条件与限制\n' >> "$R"
fi
echo "--- README tail ---"
tail -6 "$R"
echo "--- 目录 ---"
ls -1 /var/www/html/mods/root/nvunlock
