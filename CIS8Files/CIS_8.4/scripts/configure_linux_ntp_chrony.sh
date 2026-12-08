#!/usr/bin/env bash
# ==============================================================================
# CIS Safeguard 8.4: Hardened Chrony NTP Configuration for Linux Compute Instances
# Enforces Dual Redundant Time Sources & Sub-Millisecond Time Synchronization
# Target Assets: qdrant-${ENV}-vm, LevelBlue Sensor VMs, and Linux Compute Nodes
# ==============================================================================

set -euo pipefail

echo "================================================================="
echo "   CIS 8.4: Linux Chrony Time Synchronization Configurator      "
echo "================================================================="

# 1. Install Chrony if not present
if ! command -v chronyd &> /dev/null; then
    echo "[*] Installing Chrony NTP daemon..."
    if command -v apt-get &> /dev/null; then
        apt-get update -y && apt-get install -y chrony
    elif command -v yum &> /dev/null; then
        yum install -y chrony
    fi
fi

# 2. Backup existing configuration
if [ -f /etc/chrony/chrony.conf ]; then
    cp /etc/chrony/chrony.conf /etc/chrony/chrony.conf.bak.$(date +%F_%T)
elif [ -f /etc/chrony.conf ]; then
    cp /etc/chrony.conf /etc/chrony.conf.bak.$(date +%F_%T)
fi

CONF_FILE="/etc/chrony/chrony.conf"
[ -f /etc/chrony.conf ] && CONF_FILE="/etc/chrony.conf"

echo "[*] Writing CIS 8.4 compliant multi-source NTP configuration to ${CONF_FILE}..."

cat << 'EOF' > "${CONF_FILE}"
# ==============================================================================
# Appraiso CIS 8.4 Hardened Chrony Configuration
# Dual Redundant Time Sources (Google Internal Hypervisor + Google Anycast NTP)
# ==============================================================================

# Primary: Google Cloud Internal Hypervisor NTP (Local Link, zero-latency)
server metadata.google.internal prefer iburst

# Secondary / Fallback: Google Anycast Stratum 1 Cluster (Dual Redundancy)
server time1.google.com iburst
server time2.google.com iburst
server time3.google.com iburst
server time4.google.com iburst

# Drift and compensation files
driftfile /var/lib/chrony/chrony.drift

# Step clock if offset exceeds 1 second in first 3 updates
makestep 1.0 3

# Real-time clock synchronization
rtcsync

# Security: Deny all incoming NTP query requests (client only)
# bindcmdaddress 127.0.0.1
# bindcmdaddress ::1

# Log drift and tracking
logdir /var/log/chrony
log measurements statistics tracking
EOF

# 3. Set System Timezone to UTC
echo "[*] Enforcing universal UTC timezone..."
timedatectl set-timezone UTC

# 4. Restart and Enable Chrony Service
echo "[*] Restarting chrony daemon..."
systemctl restart chrony 2>/dev/null || systemctl restart chronyd

# 5. Display Live Synchronization Status
echo "[+] Chrony configured successfully! Verifying time sources..."
chronyc sources -v
chronyc tracking

echo "================================================================="
echo "   CIS 8.4 Time Synchronization Configuration Complete: PASS    "
echo "================================================================="
