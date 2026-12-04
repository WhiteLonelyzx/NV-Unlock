#!/bin/bash
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
echo "=== repos ==="
curl -s -H "Authorization: token $T" "https://git.lonixbox.xyz/api/v1/user/repos?limit=50" | tr ',' '\n' | grep '"full_name"'
echo "=== nvunlock search ==="
curl -s -H "Authorization: token $T" "https://git.lonixbox.xyz/api/v1/repos/search?q=nvunlock" | tr ',' '\n' | grep '"full_name"' || echo "(none)"
