#!/bin/bash
set -e
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
API=https://git.lonixbox.xyz/api/v1
REPO=$API/repos/lonix/NV-Unlock
D=/var/www/html/mods/root/nvunlock

python3 - <<'PY'
import json
body = """资料包归档 · 2026-11-16

- 收录 nv-uefi-unlocker v2.1.8、usbstick（GA10x，含 tx-require-d0.txt）、dlssg_for_sm86 v0.4.1、免 U 盘方案
- 15 项 SHA256 校验清单
- 完整下载区（650 MB 一键包）：https://lonixbox.xyz/mods/root/nvunlock/

附件只放小文件，固件与二进制在下载区。"""
json.dump({"tag_name":"v2026.11.16","name":"v2026.11.16 · 资料包归档","body":body,"target_commitish":"main"},
          open("/tmp/relpayload.json","w"), ensure_ascii=False)
PY

echo "=== create release ==="
curl -s -X POST -H "Authorization: token $T" -H "Content-Type: application/json" --data-binary @/tmp/relpayload.json "$REPO/releases" -o /tmp/relout.json
head -c 300 /tmp/relout.json; echo
RID=$(python3 -c "import json;print(json.load(open('/tmp/relout.json')).get('id',''))")
echo "release id=$RID"
[ -z "$RID" ] && exit 1

cp "$D/05-校验值/文件校验值.txt" /tmp/SHA256SUMS.txt
for f in "$D/05-免U盘解锁/toolkit.zip" "$D/05-免U盘解锁/rtx30-unlock.zip" "/tmp/SHA256SUMS.txt"; do
  n=$(basename "$f")
  code=$(curl -s -o /tmp/up.json -w '%{http_code}' -X POST -H "Authorization: token $T" -F "attachment=@$f" "$REPO/releases/$RID/assets?name=$n")
  echo "  $n -> HTTP $code"
done

echo "=== release verify ==="
curl -s -H "Authorization: token $T" "$REPO/releases/tags/v2026.11.16" | python3 -c "
import json,sys
d=json.load(sys.stdin)
print('tag:',d['tag_name'],'| name:',d['name'],'| draft:',d['draft'])
for a in d.get('assets',[]): print(' asset:',a['name'],a['size'],'B')
"
