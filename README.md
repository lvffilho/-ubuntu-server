# Ubuntu Server Setup Scripts

A comprehensive collection of bash scripts to set up and optimize Ubuntu servers for production use.

## 📦 What's Included

### 1. **01-install-base.sh**

Base system installation script that installs:

- Core utilities (wget, curl, git, htop, btop, nvtop, etc.)
- SSL/TLS tools
- Build tools (gcc, make, cmake)
- Network diagnostics (nmap, traceroute, tcpdump)
- Text editors (vim, nano, jq)
- System monitoring (sysstat, iotop, iftop, ncdu)
- Security tools (fail2ban, ufw)
- Docker and Docker Compose (latest version)
- Archive tools (zip, unrar, p7zip)

### 2. **02-optimize-performance.sh**

Performance optimization script that configures:

- Network performance (TCP buffers, connection limits)
- Memory management (swappiness, cache pressure)
- File system limits (file handles)
- Transparent Huge Pages (disabled for databases)
- I/O scheduler optimization (mq-deadline for SSD/NVMe)
- Docker daemon optimization
- CPU governor (performance mode)

### 3. **03-create-swap.sh**

Creates a 1GB swap file with:

- Proper permissions and security
- Automatic activation
- Persistence across reboots
- Full error checking and validation

### 4. **run-all.sh**

Master script that runs all three scripts in sequence with proper error handling.

## 🚀 Quick Start

### Option 1: Run All Scripts (Recommended)

```bash
# Extract the zip file
unzip ubuntu-server-setup.zip
cd server-setup-scripts

# Make scripts executable
chmod +x *.sh

# Run all scripts
sudo ./run-all.sh
```

### Option 2: Run Individual Scripts

```bash
# Make scripts executable
chmod +x *.sh

# Run individually
sudo ./01-install-base.sh
sudo ./02-optimize-performance.sh
sudo ./03-create-swap.sh
```

## 📋 Requirements

- Ubuntu Server 20.04, 22.04, or 24.04
- Root or sudo access
- Internet connection
- At least 2GB free disk space
- Recommended: 4GB+ RAM

## 📝 Logs

All scripts create detailed logs in:

```
/var/log/server-setup/
```

Log files include:

- `install-YYYYMMDD-HHMMSS.log` - Base installation log
- `performance-YYYYMMDD-HHMMSS.log` - Performance optimization log
- `swap-YYYYMMDD-HHMMSS.log` - Swap creation log

## ✅ Post-Installation

After running the scripts:

1. **Reboot the server** (required for all changes to take effect)

   ```bash
   sudo reboot
   ```

2. **Verify Docker installation**

   ```bash
   docker --version
   docker compose version
   ```

3. **Check swap status**

   ```bash
   swapon --show
   free -h
   ```

4. **Verify system limits**

   ```bash
   ulimit -n
   sysctl vm.swappiness
   sysctl net.core.somaxconn
   ```

5. **Check THP status** (should show "never")
   ```bash
   cat /sys/kernel/mm/transparent_hugepage/enabled
   ```

## 🔧 Customization

### Change Swap Size

Edit `03-create-swap.sh` and modify:

```bash
SWAP_SIZE_MB=1024  # Change to desired size in MB (e.g., 2048 for 2GB)
```

### Modify Performance Settings

Edit `02-optimize-performance.sh` and adjust values in the sysctl section:

```bash
vm.swappiness = 10           # Lower = less swap usage (0-100)
net.core.somaxconn = 4096    # Connection backlog
```

### Skip Specific Packages

Edit `01-install-base.sh` and comment out unwanted package groups.

## 🎯 Use Cases

These scripts are optimized for servers running:

- Docker containers
- Web applications (Nginx, Apache)
- HTTP/HTTPS services
- Microservices architectures

## ⚠️ Important Notes

1. **Backup first**: These scripts modify system configuration files
2. **Review before running**: Check the scripts match your requirements
3. **Test in staging**: Try on a test server before production
4. **Reboot required**: Many optimizations need a reboot to take effect
5. **User group**: Default user is `ubuntu` - modify if using different username

## 🔍 Troubleshooting

### Docker not working

```bash
# Check Docker service status
sudo systemctl status docker

# Restart Docker
sudo systemctl restart docker

# Check if user is in docker group
groups ubuntu
```

### Swap not created

```bash
# Check logs
tail -50 /var/log/server-setup/swap-*.log

# Check disk space
df -h /

# Manually verify swap
cat /proc/swaps
```

### Performance issues

```bash
# Check applied settings
sysctl -a | grep vm.swappiness
sysctl -a | grep net.core

# View current limits
ulimit -a
```

## 📚 Documentation

For more information on optimizations:

- [Docker documentation](https://docs.docker.com/)
- [Linux kernel tuning](https://www.kernel.org/doc/Documentation/sysctl/)
- [Ubuntu server guide](https://ubuntu.com/server/docs)

## 🤝 Support

If you encounter issues:

1. Check the log files in `/var/log/server-setup/`
2. Verify your Ubuntu version: `lsb_release -a`
3. Check system resources: `free -h` and `df -h`

## 📄 License

These scripts are provided as-is for system administration purposes.
Feel free to modify and adapt for your specific needs.

## ⚡ Version

Version: 1.0
Last Updated: 2025
Compatible with: Ubuntu 20.04, 22.04, 24.04

---

**Happy Server Setup! 🚀**
