#!/bin/bash
set -e
F='/var/www/html/mods/root/nvunlock/00-说明/资料索引.md'
if ! grep -q '现行方案见' "$F"; then
  { printf '> 现行方案见 `07-本机部署说明/` 与 `08-工具包/`（2026-11-21 本机已解锁成功，+72%%）。\n> 本文是 2026-11-01 的调研索引，结论仍然有效，但部署步骤已更新。\n\n'; cat "$F"; } > /tmp/idx.md
  mv /tmp/idx.md "$F"
  chmod 644 "$F"
fi
head -4 "$F"
echo '--- 重算校验 ---'
cd /var/www/html/mods/root/nvunlock
grep -v '00-说明/资料索引.md' SHA256SUMS > /tmp/sums 2>/dev/null || true
sha256sum '00-说明/资料索引.md' >> /tmp/sums
mv /tmp/sums SHA256SUMS
chmod 644 SHA256SUMS
tail -2 SHA256SUMS