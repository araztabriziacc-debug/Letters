#!/usr/bin/env bash
# sync — همگام‌سازی با هر دو ریموت (origin و central)
set -euo pipefail
git pull origin main
git push origin main
git push central main
echo "SYNC_OK"
