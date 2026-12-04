#!/bin/bash
set -e
ls -l /tmp/nvunlock.tar.gz
mkdir -p /var/www/html/mods/root
tar -xzf /tmp/nvunlock.tar.gz -C /var/www/html/mods/root
D=/var/www/html/mods/root/nvunlock
find "$D" -type d -exec chmod 755 {} \;
find "$D" -type f -exec chmod 644 {} \;
cp /tmp/nvunlock.tar.gz "$D/nvunlock-2026-11-16.tar.gz"
chmod 644 "$D/nvunlock-2026-11-16.tar.gz"
rm -f /tmp/nvunlock.tar.gz
echo "--- top ---"
find "$D" -maxdepth 1 | sort
echo "--- size ---"
du -sh "$D"
echo "--- files ---"
find "$D" -type f | wc -l
