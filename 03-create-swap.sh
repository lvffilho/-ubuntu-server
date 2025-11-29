#!/bin/bash
# Create and configure 1GB swap file - FIXED VERSION

LOG_DIR="/var/log/server-setup"
LOG_FILE="${LOG_DIR}/swap-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$LOG_DIR"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

SWAP_SIZE_MB=1024  # 1GB in MB
SWAP_FILE="/swapfile"

log "============================================"
log "Creating ${SWAP_SIZE_MB}MB swap file..."
log "============================================"

# Check if swap file already exists
if [ -f "$SWAP_FILE" ]; then
    log "WARNING: Swap file already exists at $SWAP_FILE"
    log "Checking if it's currently in use..."
    if swapon --show | grep -q "$SWAP_FILE"; then
        log "Swap file is active, turning it off..."
        swapoff "$SWAP_FILE" >> "$LOG_FILE" 2>&1
    fi
    log "Removing existing swap file..."
    rm -f "$SWAP_FILE"
fi

# Check current swap status before
log "Current swap status BEFORE creation:"
swapon --show | tee -a "$LOG_FILE"
free -h | tee -a "$LOG_FILE"

# Create swap file using dd (more reliable than fallocate)
log "Creating swap file with dd..."
dd if=/dev/zero of=$SWAP_FILE bs=1M count=$SWAP_SIZE_MB status=progress >> "$LOG_FILE" 2>&1

if [ $? -ne 0 ]; then
    log "ERROR: Failed to create swap file"
    exit 1
fi

# Verify file was created
if [ ! -f "$SWAP_FILE" ]; then
    log "ERROR: Swap file was not created"
    exit 1
fi

log "Swap file created successfully"
ls -lh "$SWAP_FILE" | tee -a "$LOG_FILE"

# Set correct permissions (CRITICAL for security)
log "Setting permissions to 600..."
chmod 600 $SWAP_FILE

if [ $? -ne 0 ]; then
    log "ERROR: Failed to set permissions"
    exit 1
fi

# Format as swap
log "Formatting as swap..."
mkswap $SWAP_FILE 2>&1 | tee -a "$LOG_FILE"

if [ $? -ne 0 ]; then
    log "ERROR: Failed to format swap file"
    exit 1
fi

# Enable swap
log "Enabling swap..."
swapon $SWAP_FILE 2>&1 | tee -a "$LOG_FILE"

if [ $? -ne 0 ]; then
    log "ERROR: Failed to enable swap"
    log "Trying to get more information..."
    dmesg | tail -20 | tee -a "$LOG_FILE"
    exit 1
fi

# Verify swap is active
log "Verifying swap is active..."
if ! swapon --show | grep -q "$SWAP_FILE"; then
    log "ERROR: Swap file is not active!"
    exit 1
fi

log "✓ Swap is active!"

# Make swap permanent (survive reboots)
log "Making swap permanent in /etc/fstab..."
# Remove any existing swap entries for this file
sed -i "\|$SWAP_FILE|d" /etc/fstab

# Add new entry
echo "$SWAP_FILE none swap sw 0 0" >> /etc/fstab
log "✓ Added to /etc/fstab"

# Verify fstab entry
log "Verifying /etc/fstab entry..."
grep "$SWAP_FILE" /etc/fstab | tee -a "$LOG_FILE"

log "============================================"
log "Swap configuration completed successfully!"
log "============================================"
log ""
log "Current swap status AFTER creation:"
swapon --show | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"
free -h | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"
log "Swap priority and details:"
cat /proc/swaps | tee -a "$LOG_FILE"
log "============================================"
log "Log file: $LOG_FILE"
log "============================================"

echo ""
echo "============================================"
echo "✓ Swap creation complete!"
echo "============================================"
echo "Swap file: $SWAP_FILE"
echo "Size: ${SWAP_SIZE_MB}MB (1GB)"
echo ""
echo "Current status:"
swapon --show
echo ""
free -h
echo "============================================"
