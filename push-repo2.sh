#!/bin/bash
set -e
T=2736b4ff224b8686a7b8001ec6a647ad0d139c70
R=/root/nvunlock-repo
cp /tmp/README.md /tmp/CHANGELOG.md /tmp/LICENSE.md $R/
cd $R
git add -A
git commit -q -m "docs: README / CHANGELOG / LICENSE"
git push "https://lonix:${T}@git.lonixbox.xyz/lonix/NV-Unlock.git" main 2>&1 | tail -4
echo "=== files now ==="
git ls-files | cat
