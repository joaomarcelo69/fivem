#!/bin/bash

# Comprehensive FiveM Server Monitor
# Monitors server health, resources, and performance

WORKSPACE_DIR="/workspaces/fivem"
MONITOR_LOG="$WORKSPACE_DIR/monitoring.log"
ALERT_LOG="$WORKSPACE_DIR/alerts.log"

# Function to log with timestamp
log_monitor() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$MONITOR_LOG"
}

log_alert() {
    echo "[ALERT $(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$ALERT_LOG"
    echo "🚨 ALERT: $1"
}

# Check if FXServer is running
if ! pgrep -f "FXServer" > /dev/null; then
    log_alert "FXServer is not running!"
    exit 1
fi

# Monitor resource usage
FXSERVER_PID=$(pgrep -f "FXServer")
CPU_USAGE=$(ps -p $FXSERVER_PID -o %cpu --no-headers | tr -d ' ')
MEM_USAGE=$(ps -p $FXSERVER_PID -o %mem --no-headers | tr -d ' ')

log_monitor "Server Status: RUNNING | CPU: ${CPU_USAGE}% | Memory: ${MEM_USAGE}%"

# Check disk space
DISK_USAGE=$(df /workspaces | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt 85 ]; then
    log_alert "High disk usage: ${DISK_USAGE}%"
fi

# Check for errors in recent logs
if [ -f "$WORKSPACE_DIR/fxserver/run.log" ]; then
    ERROR_COUNT=$(tail -100 "$WORKSPACE_DIR/fxserver/run.log" | grep -i "error\|failed\|exception" | wc -l)
    if [ "$ERROR_COUNT" -gt 0 ]; then
        log_alert "Found $ERROR_COUNT errors in recent logs"
    fi
fi

# Check database connectivity
if command -v mysql &> /dev/null; then
    if ! mysql -h localhost -u root -e "SELECT 1;" &> /dev/null; then
        log_alert "Database connection failed"
    else
        log_monitor "Database: CONNECTED"
    fi
fi

# Monitor player count (if server is running)
PLAYER_COUNT=$(echo "list" | nc -w 1 localhost 30120 2>/dev/null | grep -o "players" | wc -l || echo "0")
log_monitor "Players Online: $PLAYER_COUNT"

echo "✅ Monitoring check completed"
