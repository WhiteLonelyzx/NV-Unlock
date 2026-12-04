#!/bin/bash
set -e
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
R=/root/nvunlock-repo
rm -rf $R
mkdir -p $R/docs $R/checksums
cp /var/www/html/mods/root/nvunlock/00-说明/资料索引.md   $R/docs/
cp /var/www/html/mods/root/nvunlock/00-说明/操作手册.md   $R/docs/
cp "/var/www/html/mods/root/nvunlock/发布记录-2026-11-16.txt" $R/docs/
cp "/var/www/html/mods/root/nvunlock/05-校验值/文件校验值.txt" $R/checksums/
cd $R
git init -q -b main
git config user.email "deploy@lonixbox.xyz"
git config user.name "lonix"
git add -A
git commit -q -m "docs: NV 算力解锁 / DLSS 资料包（2026-11-16）"
echo "=== files ==="
git ls-files
echo "=== push ==="
git push "https://lonix:${T}@git.lonixbox.xyz/lonix/NV-Unlock.git" main 2>&1 | tail -6
