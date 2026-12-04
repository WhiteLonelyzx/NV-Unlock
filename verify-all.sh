#!/bin/bash
B=https://lonixbox.xyz/mods/root/nvunlock
curl -s -o /dev/null -w 'README      : %{http_code} %{size_download}B\n' $B/README.txt
curl -s -o /dev/null -w 'CHANGELOG   : %{http_code} %{size_download}B\n' $B/CHANGELOG.md
curl -s -o /dev/null -w 'SHA256SUMS  : %{http_code} %{size_download}B\n' $B/SHA256SUMS
curl -s -o /dev/null -w 'CSV         : %{http_code} %{size_download}B\n' "$B/%E6%95%B0%E6%8D%AE/%E5%AE%9E%E6%B5%8B-TFLOPS.csv"
curl -s -o /dev/null -w 'support.md  : %{http_code} %{size_download}B\n' "$B/08-%E5%B7%A5%E5%85%B7%E5%8C%85/%E6%94%AF%E6%8C%81%E8%AE%BE%E5%A4%87.md"
curl -s -o /dev/null -w 'zip         : %{http_code} %{size_download}B\n' "$B/08-%E5%B7%A5%E5%85%B7%E5%8C%85/RTX30%E8%A7%A3%E9%94%81%E5%B7%A5%E5%85%B7%E5%8C%85-v1.0-20261121.zip"
curl -s -o /dev/null -w 'gitea repo  : %{http_code}\n' https://git.lonixbox.xyz/lonix/NV-Unlock
curl -s -o /dev/null -w 'gitea tag   : %{http_code}\n' https://git.lonixbox.xyz/lonix/NV-Unlock/src/tag/v2026.11.21
echo '--- 废弃头 ---'
head -4 /var/www/html/mods/root/nvunlock/00-说明/操作手册.md