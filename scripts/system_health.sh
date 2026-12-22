#!/usr/bin/env bash
set -euo pipefail

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
PROC_THRESHOLD=300

LOG_FILE="/var/log/system_health.log"
if ! touch "$LOG_FILE" 2>/dev/null; then
  LOG_FILE="./system_health.log"
fi

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
log_message() {
  echo "[$TIMESTAMP] $1" | tee -a "$LOG_FILE"
}

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | awk '{printf "%.0f", $1}')
MEM_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2) * 100}')
DISK_USAGE=$(df / | awk 'NR==2 {gsub("%", ""); print $5}')
PROC_COUNT=$(ps -e --no-headers | wc -l)

log_message "INFO: Health Check | CPU: ${CPU_USAGE}% | Memory: ${MEM_USAGE}% | Disk (/): ${DISK_USAGE}% | Processes: ${PROC_COUNT}"

if (( CPU_USAGE > CPU_THRESHOLD )); then
  log_message "ALERT: High CPU usage detected! (${CPU_USAGE}% > ${CPU_THRESHOLD}%)"
fi
if (( MEM_USAGE > MEM_THRESHOLD )); then
  log_message "ALERT: High Memory usage detected! (${MEM_USAGE}% > ${MEM_THRESHOLD}%)"
fi
if (( DISK_USAGE > DISK_THRESHOLD )); then
  log_message "ALERT: High Disk usage on / detected! (${DISK_USAGE}% > ${DISK_THRESHOLD}%)"
fi
if (( PROC_COUNT > PROC_THRESHOLD )); then
  log_message "ALERT: High number of running processes! (${PROC_COUNT} > ${PROC_THRESHOLD})"
fi
