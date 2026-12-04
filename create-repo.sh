#!/bin/bash
set -e
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
API=https://git.lonixbox.xyz/api/v1
echo "=== create repo ==="
curl -s -X POST -H "Authorization: token $T" -H "Content-Type: application/json"   -d '{"name":"NV-Unlock","private":false,"auto_init":false,"default_branch":"main","description":"NVIDIA GeForce 算力解锁与民间 DLSS 资料包（RTX 20/30/40）：nv-uefi-unlocker、nvidia-patch、dlssg_for_sm86、免U盘方案","license":"GPL-2.0"}'   "$API/user/repos" | tr ',' '\n' | grep -E '"(full_name|html_url|ssh_url|clone_url|default_branch|private)"' || true
echo "=== verify ==="
curl -s -H "Authorization: token $T" "$API/repos/lonix/NV-Unlock" | tr ',' '\n' | grep -E '"(full_name|default_branch|empty|private)"' || true
