#!/bin/bash
# Master script to run all setup scripts in sequence

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "============================================"
echo "Ubuntu Server Complete Setup"
echo "============================================"
echo "This will run all setup scripts in sequence:"
echo "  1. Base installation (packages, Docker)"
echo "  2. Performance optimization"
echo "  3. Swap file creation (1GB)"
echo ""
echo "All logs will be saved to: /var/log/server-setup/"
echo "============================================"
echo ""
echo "Continue? (y/n)"
read -r response

if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Setup cancelled."
    exit 0
fi

echo ""
echo "============================================"
echo "Step 1/3: Base Installation"
echo "============================================"
bash "${SCRIPT_DIR}/01-install-base.sh"
if [ $? -ne 0 ]; then
    echo "ERROR: Base installation failed. Check logs in /var/log/server-setup/"
    exit 1
fi

echo ""
echo "============================================"
echo "Step 2/3: Performance Optimization"
echo "============================================"
bash "${SCRIPT_DIR}/02-optimize-performance.sh"
if [ $? -ne 0 ]; then
    echo "ERROR: Performance optimization failed. Check logs in /var/log/server-setup/"
    exit 1
fi

echo ""
echo "============================================"
echo "Step 3/3: Swap File Creation"
echo "============================================"
bash "${SCRIPT_DIR}/03-create-swap.sh"
if [ $? -ne 0 ]; then
    echo "ERROR: Swap creation failed. Check logs in /var/log/server-setup/"
    exit 1
fi

echo ""
echo "============================================"
echo "All Setup Scripts Completed Successfully!"
echo "============================================"
echo "Logs location: /var/log/server-setup/"
echo ""
echo "Summary of changes:"
echo "  ✓ System packages updated and installed"
echo "  ✓ Docker and Docker Compose installed"
echo "  ✓ Performance optimizations applied"
echo "  ✓ 1GB swap file created and activated"
echo ""
echo "============================================"
echo "IMPORTANT: A reboot is required to apply all changes."
echo "============================================"
echo ""
echo "Reboot now? (y/n)"
read -r response

if [[ "$response" =~ ^[Yy]$ ]]; then
    echo "Rebooting in 5 seconds... (Ctrl+C to cancel)"
    sleep 5
    reboot
else
    echo ""
    echo "Please reboot manually when ready:"
    echo "  sudo reboot"
    echo ""
fi
