#!/bin/bash

# Performance Monitor for FiveM Server
# Monitors CPU, Memory, and Database performance

FXSERVER_PID=$(pgrep -f "FXServer")
LOG_FILE="/workspaces/fivem/performance.log"

if [ -n "$FXSERVER_PID" ]; then
    # Get resource usage
    CPU_USAGE=$(ps -p $FXSERVER_PID -o %cpu --no-headers)
    MEM_USAGE=$(ps -p $FXSERVER_PID -o %mem --no-headers)
    
    # Log performance data
    echo "$(date '+%Y-%m-%d %H:%M:%S') - CPU: ${CPU_USAGE}% | Memory: ${MEM_USAGE}%" >> "$LOG_FILE"
    
    # Check for high usage and alert
    if (( $(echo "$CPU_USAGE > 80.0" | bc -l) )); then
        echo "WARNING: High CPU usage detected: ${CPU_USAGE}%"
    fi
    
    if (( $(echo "$MEM_USAGE > 80.0" | bc -l) )); then
        echo "WARNING: High Memory usage detected: ${MEM_USAGE}%"
    fi
else
    echo "FXServer not running"
fi
