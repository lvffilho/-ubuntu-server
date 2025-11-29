#!/bin/bash
# Performance optimization script for Ubuntu server - Generic optimizations

LOG_DIR="/var/log/server-setup"
LOG_FILE="${LOG_DIR}/performance-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$LOG_DIR"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "============================================"
log "Performance Optimization Started"
log "============================================"

# ============================================
# SYSTEM LIMITS AND KERNEL PARAMETERS
# ============================================
log "Backing up configuration files..."
cp /etc/sysctl.conf /etc/sysctl.conf.backup
cp /etc/security/limits.conf /etc/security/limits.conf.backup

log "Applying kernel parameters..."
cat >> /etc/sysctl.conf << 'EOF'

# ============================================
# Network Performance
# ============================================
# Increase TCP buffer sizes
net.core.rmem_max = 134217728
net.core.wmem_max = 134217728
net.ipv4.tcp_rmem = 4096 87380 67108864
net.ipv4.tcp_wmem = 4096 65536 67108864

# Increase connection backlog
net.core.somaxconn = 4096
net.core.netdev_max_backlog = 5000

# TCP optimization
net.ipv4.tcp_max_syn_backlog = 8096
net.ipv4.tcp_slow_start_after_idle = 0
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
net.ipv4.ip_local_port_range = 10240 65535

# ============================================
# Memory Management
# ============================================
# Swappiness (lower = less swap usage, good for databases)
vm.swappiness = 10

# Cache pressure (lower = keep more inodes/dentries cached)
vm.vfs_cache_pressure = 50

# Dirty page management
vm.dirty_ratio = 15
vm.dirty_background_ratio = 5

# Overcommit memory
vm.overcommit_memory = 1

# ============================================
# File System
# ============================================
# Increase file handles
fs.file-max = 2097152
fs.nr_open = 2097152

# ============================================
# Shared Memory
# ============================================
kernel.shmmax = 17179869184
kernel.shmall = 4194304

EOF

log "Applying sysctl changes..."
sysctl -p >> "$LOG_FILE" 2>&1

log "Configuring system limits..."
cat >> /etc/security/limits.conf << 'EOF'

# Generic limits for all services
*                soft    nofile          65536
*                hard    nofile          65536
*                soft    nproc           65536
*                hard    nproc           65536

EOF

# ============================================
# DISABLE TRANSPARENT HUGE PAGES
# ============================================
log "Disabling Transparent Huge Pages..."
cat > /etc/systemd/system/disable-thp.service << 'EOF'
[Unit]
Description=Disable Transparent Huge Pages (THP)
DefaultDependencies=no
After=sysinit.target local-fs.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'echo never > /sys/kernel/mm/transparent_hugepage/enabled'
ExecStart=/bin/sh -c 'echo never > /sys/kernel/mm/transparent_hugepage/defrag'

[Install]
WantedBy=basic.target
EOF

systemctl daemon-reload >> "$LOG_FILE" 2>&1
systemctl enable disable-thp.service >> "$LOG_FILE" 2>&1
systemctl start disable-thp.service >> "$LOG_FILE" 2>&1

# ============================================
# I/O SCHEDULER OPTIMIZATION
# ============================================
log "Configuring I/O scheduler..."
cat > /etc/udev/rules.d/60-scheduler.rules << 'EOF'
# Set mq-deadline scheduler for SSD/NVMe
ACTION=="add|change", KERNEL=="sd[a-z]|nvme[0-9]n[0-9]", ATTR{queue/scheduler}="mq-deadline"
EOF

# ============================================
# DOCKER DAEMON OPTIMIZATION
# ============================================
log "Configuring Docker daemon..."
mkdir -p /etc/docker
cat > /etc/docker/daemon.json << 'EOF'
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "storage-driver": "overlay2",
  "default-ulimits": {
    "nofile": {
      "Name": "nofile",
      "Hard": 65536,
      "Soft": 65536
    }
  }
}
EOF

# ============================================
# CPU GOVERNOR (Performance mode)
# ============================================
log "Setting CPU governor to performance mode..."
echo 'GOVERNOR="performance"' > /etc/default/cpufrequtils
systemctl restart cpufrequtils 2>/dev/null || true

log "============================================"
log "Performance optimization completed!"
log "============================================"
log "Applied optimizations:"
log "  ✓ Kernel parameters (networking, memory, I/O)"
log "  ✓ System limits (file handles, processes)"
log "  ✓ Transparent Huge Pages disabled"
log "  ✓ I/O scheduler optimized for SSD"
log "  ✓ Docker daemon configured with log rotation"
log "  ✓ CPU governor set to performance"
log "============================================"
log "Log file: $LOG_FILE"
log "============================================"

echo ""
echo "============================================"
echo "Performance optimization complete!"
echo "Log file: $LOG_FILE"
echo "============================================"
