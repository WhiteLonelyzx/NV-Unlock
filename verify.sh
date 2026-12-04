#!/bin/bash
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
API=https://git.lonixbox.xyz/api/v1
echo "=== repo page ==="
curl -s -o /dev/null -w 'repo:%{http_code}\n' https://git.lonixbox.xyz/lonix/NV-Unlock
curl -s -o /dev/null -w 'release:%{http_code}\n' https://git.lonixbox.xyz/lonix/NV-Unlock/releases/tag/v2026.11.16
curl -s -o /dev/null -w 'readme:%{http_code}\n' https://git.lonixbox.xyz/lonix/NV-Unlock/raw/branch/main/README.md
echo "=== commits ==="
curl -s -H "Authorization: token $T" "$API/repos/lonix/NV-Unlock/commits?limit=5" | tr ',' '\n' | grep '"message"' | head -5
echo "=== homepage ==="
curl -s https://lonixbox.xyz/ | grep -o 'NV-Unlock' | head -3
curl -s https://lonixbox.xyz/ | grep -o 'nvunlock' | head -3
