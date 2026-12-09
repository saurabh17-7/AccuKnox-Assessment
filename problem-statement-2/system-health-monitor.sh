
#!/bin/bash

export LC_ALL=C

# Configurable thresholds
CPU_THRESHOLD=${CPU_THRESHOLD:-80}
MEMORY_THRESHOLD=${MEMORY_THRESHOLD:-80}
DISK_THRESHOLD=${DISK_THRESHOLD:-80}
PROCESS_THRESHOLD=${PROCESS_THRESHOLD:-200}

# Configure log directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
LOG_FILE="$LOG_DIR/system-health.log"

mkdir -p "$LOG_DIR" || exit 1

# Display output and save it to the log file
exec > >(tee -a "$LOG_FILE") 2>&1

# Calculate CPU usage using Linux kernel statistics
get_cpu_usage() {
    local cpu user nice system idle iowait irq softirq steal rest

    read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    local idle1=$((idle + iowait))
    local total1=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 1

    read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    local idle2=$((idle + iowait))
    local total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

    local total_diff=$((total2 - total1))
    local idle_diff=$((idle2 - idle1))

    if [ "$total_diff" -gt 0 ]; then
        echo $((100 * (total_diff - idle_diff) / total_diff))
    else
        echo "N/A"
    fi
}

# Collect system metrics
CPU_USAGE=$(get_cpu_usage)

MEMORY_USAGE=$(free -m | awk '/^Mem:/ {printf "%.0f", ($2-$7)/$2 * 100}')

DISK_USAGE=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')

PROCESS_COUNT=$(ps -e --no-headers | wc -l)

RUNNING_PROCESSES=$(ps -eo stat= | awk '$1 ~ /^R/ {count++} END {print count+0}')

ALERT_COUNT=0

# Reusable function for checking thresholds
check_metric() {
    local name="$1"
    local usage="$2"
    local threshold="$3"
    local unit="$4"

    echo "$name: ${usage}${unit}"
    echo "$name Threshold: ${threshold}${unit}"

    if [[ ! "$usage" =~ ^[0-9]+$ ]]; then
        echo "ALERT: Unable to collect $name metric"
        ALERT_COUNT=$((ALERT_COUNT + 1))

    elif [[ ! "$threshold" =~ ^[0-9]+$ ]]; then
        echo "ALERT: Invalid threshold for $name"
        ALERT_COUNT=$((ALERT_COUNT + 1))

    elif [ "$usage" -gt "$threshold" ]; then
        echo "ALERT: $name exceeds threshold!"
        ALERT_COUNT=$((ALERT_COUNT + 1))

    else
        echo "$name Status: Normal"
    fi

    echo "----------------------------------------"
}

# Display system information
echo "========================================"
echo "       SYSTEM HEALTH MONITORING"
echo "========================================"
echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "System Uptime: $(uptime -p)"
echo "----------------------------------------"

# Check system metrics
check_metric "CPU Usage" "$CPU_USAGE" "$CPU_THRESHOLD" "%"
check_metric "Memory Usage" "$MEMORY_USAGE" "$MEMORY_THRESHOLD" "%"
check_metric "Disk Usage" "$DISK_USAGE" "$DISK_THRESHOLD" "%"
check_metric "Total Processes" "$PROCESS_COUNT" "$PROCESS_THRESHOLD" ""

# Display actively running processes
echo "Running/Runnable Processes: $RUNNING_PROCESSES"
echo "----------------------------------------"

# Top 5 CPU-consuming processes
echo "Top 5 CPU-consuming processes:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo "----------------------------------------"

# Top 5 memory-consuming processes
echo "Top 5 Memory-consuming processes:"
ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 6

echo "----------------------------------------"

# Final health summary
echo "Total Alerts: $ALERT_COUNT"

if [ "$ALERT_COUNT" -eq 0 ]; then
    echo "Overall System Status: HEALTHY"
else
    echo "Overall System Status: WARNING"
fi

echo "Log File: $LOG_FILE"
echo "========================================"
echo "       HEALTH CHECK COMPLETED"
echo "========================================"
echo ""
