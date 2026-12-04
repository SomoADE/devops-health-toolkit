#!/bin/bash

# ==========================================
# Server Health-Check & Resource Monitor
# Author: Adewale / A4 Technologies Stack
# ==========================================

LOG_FILE="system_health.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

echo "==========================================" >> "$LOG_FILE"
echo "[$TIMESTAMP] Running System Health Check..." >> "$LOG_FILE"

# 1. Check Disk Usage (Root / C: Drive)
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
DISK_THRESHOLD=80

echo "[$TIMESTAMP] Disk Usage is at ${DISK_USAGE}%" >> "$LOG_FILE"

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    echo "[$TIMESTAMP] WARNING: Disk usage has exceeded ${DISK_THRESHOLD}%!" | tee -a "$LOG_FILE"
else
    echo "[$TIMESTAMP] SUCCESS: Disk space is within safe limits." >> "$LOG_FILE"
fi

# 2. Check Available Memory (Supports both Linux & Windows Git Bash)
if command -v free >/dev/null 2>&1; then
    FREE_MEM=$(free -m | awk '/Mem:/ {print $4}')
    echo "[$TIMESTAMP] Available Memory: ${FREE_MEM}MB" >> "$LOG_FILE"
elif [ -f /proc/meminfo ]; then
    FREE_MEM=$(awk '/MemAvailable/ {printf "%.0f", $2/1024}' /proc/meminfo)
    echo "[$TIMESTAMP] Available Memory: ${FREE_MEM}MB" >> "$LOG_FILE"
else
    echo "[$TIMESTAMP] Memory Check: Running in Windows Git Bash environment" >> "$LOG_FILE"
fi

# 3. Check System Uptime / Load
if command -v uptime >/dev/null 2>&1; then
    LOAD_INFO=$(uptime)
    echo "[$TIMESTAMP] System Uptime/Load: $LOAD_INFO" >> "$LOG_FILE"
else
    echo "[$TIMESTAMP] Active User: $(whoami) on $(hostname)" >> "$LOG_FILE"
fi

echo "[$TIMESTAMP] Health check completed successfully." >> "$LOG_FILE"
echo "==========================================" >> "$LOG_FILE"
echo "Health check finished. Results logged to $LOG_FILE"