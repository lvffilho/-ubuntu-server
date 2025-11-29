#!/bin/bash
# System verification script - Check installation and optimization status

echo "============================================"
echo "Ubuntu Server Setup - Verification Script"
echo "============================================"
echo ""

# Color codes for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_status() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓${NC} $1"
        return 0
    else
        echo -e "${RED}✗${NC} $1"
        return 1
    fi
}

echo "=== System Information ==="
echo "Hostname: $(hostname)"
echo "OS: $(lsb_release -d | cut -f2)"
echo "Kernel: $(uname -r)"
echo "Uptime: $(uptime -p)"
echo ""

echo "=== Docker Installation ==="
docker --version > /dev/null 2>&1
check_status "Docker installed"

docker compose version > /dev/null 2>&1
check_status "Docker Compose installed"

systemctl is-active --quiet docker
check_status "Docker service running"

groups ubuntu | grep -q docker
check_status "User 'ubuntu' in docker group"
echo ""

echo "=== Swap Configuration ==="
if swapon --show | grep -q "/swapfile"; then
    echo -e "${GREEN}✓${NC} Swap file active"
    swapon --show
else
    echo -e "${RED}✗${NC} Swap file not active"
fi
echo ""
echo "Memory and Swap:"
free -h
echo ""

echo "=== Performance Settings ==="

# Check swappiness
SWAPPINESS=$(sysctl -n vm.swappiness)
if [ "$SWAPPINESS" -eq 10 ]; then
    echo -e "${GREEN}✓${NC} vm.swappiness = $SWAPPINESS (optimized)"
else
    echo -e "${YELLOW}⚠${NC} vm.swappiness = $SWAPPINESS (expected: 10)"
fi

# Check somaxconn
SOMAXCONN=$(sysctl -n net.core.somaxconn)
if [ "$SOMAXCONN" -eq 4096 ]; then
    echo -e "${GREEN}✓${NC} net.core.somaxconn = $SOMAXCONN (optimized)"
else
    echo -e "${YELLOW}⚠${NC} net.core.somaxconn = $SOMAXCONN (expected: 4096)"
fi

# Check file limits
FILE_MAX=$(sysctl -n fs.file-max)
if [ "$FILE_MAX" -eq 2097152 ]; then
    echo -e "${GREEN}✓${NC} fs.file-max = $FILE_MAX (optimized)"
else
    echo -e "${YELLOW}⚠${NC} fs.file-max = $FILE_MAX (expected: 2097152)"
fi

# Check THP
THP_STATUS=$(cat /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null | grep -o '\[.*\]' | tr -d '[]')
if [ "$THP_STATUS" = "never" ]; then
    echo -e "${GREEN}✓${NC} Transparent Huge Pages: $THP_STATUS (optimized)"
else
    echo -e "${YELLOW}⚠${NC} Transparent Huge Pages: $THP_STATUS (expected: never)"
fi

# Check nofile limit
NOFILE_LIMIT=$(ulimit -n)
if [ "$NOFILE_LIMIT" -ge 65536 ]; then
    echo -e "${GREEN}✓${NC} File descriptor limit: $NOFILE_LIMIT (optimized)"
else
    echo -e "${YELLOW}⚠${NC} File descriptor limit: $NOFILE_LIMIT (expected: 65536)"
fi
echo ""

echo "=== Disk Usage ==="
df -h / | tail -n 1
echo ""

echo "=== Installed Tools ==="
TOOLS=("git" "docker" "htop" "vim" "jq" "curl" "wget")
for tool in "${TOOLS[@]}"; do
    if command -v "$tool" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $tool"
    else
        echo -e "${RED}✗${NC} $tool"
    fi
done
echo ""

echo "=== Network Configuration ==="
echo "Active network interfaces:"
ip -brief addr show | grep UP
echo ""

echo "=== Security ==="
systemctl is-active --quiet fail2ban
check_status "fail2ban service"

systemctl is-active --quiet ufw
check_status "ufw service"
echo ""

echo "=== Recent Logs ==="
if [ -d "/var/log/server-setup" ]; then
    echo "Setup logs available in /var/log/server-setup/"
    ls -lh /var/log/server-setup/ | tail -n +2
else
    echo -e "${YELLOW}⚠${NC} No setup logs found"
fi
echo ""

echo "============================================"
echo "Verification Complete"
echo "============================================"
echo ""
echo "Recommendations:"
if [ "$SWAPPINESS" -ne 10 ] || [ "$SOMAXCONN" -ne 4096 ] || [ "$THP_STATUS" != "never" ]; then
    echo "  • Some optimizations not applied - reboot may be required"
fi
if ! groups ubuntu | grep -q docker; then
    echo "  • User needs to log out and back in for docker group"
fi
echo ""
