#!/bin/bash
echo "=== public repo api ==="
curl -s "https://git.lonixbox.xyz/api/v1/repos/lonix/NV-Unlock" | tr ',' '\n' | grep -E '"(full_name|private|default_branch|size|open_issues_count)"'
echo "=== public repo list (lonix) ==="
curl -s "https://git.lonixbox.xyz/api/v1/users/lonix/repos?limit=50" | tr ',' '\n' | grep '"full_name"'
echo "=== mods list root ==="
curl -s https://lonixbox.xyz/mods/__list/root/ | tr ',' '\n' | grep '"name"'
