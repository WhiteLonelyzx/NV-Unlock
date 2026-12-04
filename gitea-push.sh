#!/bin/bash
set -e
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
cd /root
rm -rf nvunlock-repo
git clone -q "https://lonix:${T}@git.lonixbox.xyz/lonix/NV-Unlock.git" nvunlock-repo
cd nvunlock-repo
mkdir -p docs/数据
cp /tmp/upload/README.md README.md
cp /tmp/upload/CHANGELOG.md CHANGELOG.md
cp /tmp/upload/使用说明.txt "docs/RTX3060-Laptop-实测.md"
cp /tmp/upload/支持设备.md "docs/支持设备.md"
cp /tmp/upload/实测-TFLOPS.csv "docs/数据/实测-TFLOPS.csv"
git add -A
git -c user.name=lonix -c user.email=deploy@lonixbox.xyz commit -q -m "docs: RTX 3060 Laptop 实测——解锁成功 +72%，RTD3 是关键" || echo "nothing to commit"
git push -q origin main
git tag -f v2026.11.21 >/dev/null 2>&1 || true
git push -q -f origin v2026.11.21
echo '--- log ---'
git log --oneline -3
echo '--- files ---'
git ls-files | head -20