#!/bin/bash
set -e
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
API=https://git.lonixbox.xyz/api/v1
REPO=$API/repos/lonix/NV-Unlock
D=/var/www/html/mods/root/nvunlock

BODY='资料包归档 · 2026-11-16

- 收录 nv-uefi-unlocker v2.1.8、usbstick（GA10x，含 tx-require-d0.txt）、dlssg_for_sm86 v0.4.1、免U盘方案
- 15 项 SHA256 校验清单
- 完整下载区（650 MB 一键包）：https://lonixbox.xyz/mods/root/nvunlock/

附件只放小文件，固件与二进制在下载区。'

echo "=== create release ==="
curl -s -X POST -H "Authorization: token $T" -H "Content-Type: application/json"   -d "{\"tag_name\":\"v2026.11.16\",\"name\":\"v2026.11.16 · 资料包归档\",\"body\":\"$BODY\",\"target_commitish\":\"main\"}"   "$REPO/releases" -o /tmp/rel.json
grep -o '"id":[0-9]*' /tmp/rel.json | head -1
RID=$(grep -o '"id":[0-9]*' /tmp/rel.json | head -1 | cut -d: -f2)
echo "release id=$RID"

echo "=== upload assets ==="
cp "$D/05-校验值/文件校验值.txt" /tmp/SHA256SUMS.txt
for f in "$D/05-免U盘解锁/toolkit.zip" "$D/05-免U盘解锁/rtx30-unlock.zip" "/tmp/SHA256SUMS.txt"; do
  n=$(basename "$f")
  code=$(curl -s -o /tmp/up.json -w '%{http_code}' -X POST -H "Authorization: token $T"      -F "attachment=@$f" "$REPO/releases/$RID/assets?name=$n")
  echo "  $n -> HTTP $code"
done
echo "=== verify ==="
curl -s -H "Authorization: token $T" "$REPO/releases" | tr ',' '\n' | grep -E '"(tag_name|name)"' | head -6
curl -s -H "Authorization: token $T" "$REPO/releases/tags/v2026.11.16" | tr ',' '\n' | grep '"name"' | head -8
