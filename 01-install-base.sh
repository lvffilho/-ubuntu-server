#!/bin/bash
# Ubuntu Server Base Installation Script with Logging
# Creates detailed logs of the installation process

# ============================================
# LOGGING SETUP
# ============================================
LOG_DIR="/var/log/server-setup"
LOG_FILE="${LOG_DIR}/install-$(date +%Y%m%d-%H%M%S).log"

# Create log directory
mkdir -p "$LOG_DIR"

# Function to log messages
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Function to log and execute commands
exec_log() {
    log "Executing: $1"
    eval "$1" >> "$LOG_FILE" 2>&1
    local status=$?
    if [ $status -eq 0 ]; then
        log "✓ Success: $1"
    else
        log "✗ Failed: $1 (exit code: $status)"
    fi
    return $status
}

# Start logging
log "============================================"
log "Ubuntu Server Base Installation Started"
log "============================================"
log "Hostname: $(hostname)"
log "OS: $(lsb_release -d | cut -f2)"
log "Kernel: $(uname -r)"
log "============================================"

# ============================================
# SYSTEM UPDATE
# ============================================
log "Starting system update..."
exec_log "apt update"
exec_log "apt upgrade -y"

# ============================================
# CORE UTILITIES AND SYSTEM TOOLS
# ============================================
log "Installing core utilities and system tools..."
exec_log "apt install wget curl git htop aptitude neofetch btop nvtop gdebi net-tools file lsb-release dirmngr gpg gawk tree tmux screen -y"

# ============================================
# SSL/TLS AND REPOSITORY MANAGEMENT
# ============================================
log "Installing SSL/TLS and repository management tools..."
exec_log "apt install apt-transport-https ca-certificates software-properties-common -y"

# ============================================
# BUILD TOOLS AND COMPILERS
# ============================================
log "Installing build tools and compilers..."
exec_log "apt install build-essential automake gcc make cmake -y"

# ============================================
# CLOUD STORAGE AND SYNC
# ============================================
log "Installing cloud storage tools..."
exec_log "apt install rclone -y"

# ============================================
# ARCHIVE AND COMPRESSION TOOLS
# ============================================
log "Installing archive and compression tools..."
exec_log "apt install unrar zip unzip p7zip-full p7zip-rar rar -y"

# ============================================
# NETWORK TOOLS AND DIAGNOSTICS
# ============================================
log "Installing network tools and diagnostics..."
exec_log "apt install traceroute nmap dnsutils iperf3 telnet tcpdump -y"

# ============================================
# TEXT EDITORS AND PROCESSING
# ============================================
log "Installing text editors and processing tools..."
exec_log "apt install vim nano jq -y"

# ============================================
# SYSTEM MONITORING AND PERFORMANCE
# ============================================
log "Installing system monitoring and performance tools..."
exec_log "apt install sysstat iotop iftop ncdu cpufrequtils -y"

# ============================================
# SECURITY TOOLS
# ============================================
log "Installing security tools..."
exec_log "apt install fail2ban ufw -y"

# ============================================
# DOCKER INSTALLATION
# ============================================
log "Removing old Docker installations..."
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
    exec_log "apt-get remove $pkg"
done

log "Setting up Docker repository..."
exec_log "install -m 0755 -d /etc/apt/keyrings"
exec_log "curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc"
exec_log "chmod a+r /etc/apt/keyrings/docker.asc"

log "Adding Docker repository to sources..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null 2>&1

exec_log "apt-get update"

log "Installing Docker..."
exec_log "apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y"

# ============================================
# USER CONFIGURATION
# ============================================
log "Adding user to Docker group..."
exec_log "usermod -aG docker ubuntu"

# ============================================
# FINAL CLEANUP
# ============================================
log "Performing final cleanup..."
exec_log "apt update"
exec_log "apt upgrade -y"
exec_log "apt autoremove -y"
exec_log "apt autoclean"

# ============================================
# INSTALLATION SUMMARY
# ============================================
log "============================================"
log "Installation Summary"
log "============================================"
log "Docker version: $(docker --version 2>/dev/null || echo 'Not installed')"
log "Docker Compose version: $(docker compose version 2>/dev/null || echo 'Not installed')"
log "Git version: $(git --version 2>/dev/null || echo 'Not installed')"
log "Python3 version: $(python3 --version 2>/dev/null || echo 'Not installed')"
log "============================================"
log "Disk usage after installation:"
df -h / | tee -a "$LOG_FILE"
log "============================================"
log "Base installation completed successfully!"
log "Log file saved to: $LOG_FILE"
log "============================================"

echo ""
echo "============================================"
echo "Base installation complete!"
echo "Log file: $LOG_FILE"
echo "============================================"
