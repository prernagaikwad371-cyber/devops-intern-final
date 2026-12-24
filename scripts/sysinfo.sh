
#!/usr/bin/env bash
set -euo pipefail

echo "===== SYSTEM INFORMATION ====="

echo "Current User: $(whoami)"
echo "Effective UID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel Release: $(uname -r)"
echo "System Date: $(date -Iseconds)"

echo ""
echo "===== DISK USAGE ====="
df -h

echo ""
echo "===== MEMORY USAGE ====="
free -h

echo ""
echo "===== DOCKER STATUS ====="

if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        echo "Docker daemon is running."
    else
        echo "Docker daemon is unavailable."
    fi
else
    echo "Docker is not installed."
fi
