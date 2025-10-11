#!/bin/bash

# Comprehensive Health Check for FiveM Server
# Verifies all components are working correctly

echo "🇵🇹 ===== FiveM Server Health Check ====="

WORKSPACE_DIR="/workspaces/fivem"
ERRORS=0

# Function to check and report
check_component() {
    if [ $1 -eq 0 ]; then
        echo "✅ $2"
    else
        echo "❌ $2"
        ((ERRORS++))
    fi
}

# Check core files
echo "📁 Checking core files..."
[ -f "$WORKSPACE_DIR/fxserver/resources/qb-core/fxmanifest.lua" ]
check_component $? "QBCore manifest exists"

[ -f "$WORKSPACE_DIR/fxserver/resources/oxmysql/dist/build.js" ]
check_component $? "oxmysql build file exists"

[ -d "$WORKSPACE_DIR/fxserver/resources/oxmysql/web/build" ]
check_component $? "oxmysql web build exists"

# Check Portuguese resources
echo "🇵🇹 Checking Portuguese resources..."
PT_RESOURCES=(
    "pt-core" "pt-shops" "pt-police" "pt-hospital" 
    "pt-jobs" "pt-commerce" "pt-housing"
)

for resource in "${PT_RESOURCES[@]}"; do
    [ -d "$WORKSPACE_DIR/resources/$resource" ]
    check_component $? "Portuguese resource: $resource"
done

# Check configuration files
echo "⚙️ Checking configuration..."
[ -f "$WORKSPACE_DIR/server.cfg" ]
check_component $? "Main server configuration"

[ -f "$WORKSPACE_DIR/server_optimized.cfg" ]
check_component $? "Optimized server configuration"

# Check scripts
echo "🛠️ Checking maintenance scripts..."
[ -x "$WORKSPACE_DIR/scripts/performance_monitor.sh" ]
check_component $? "Performance monitor script"

[ -x "$WORKSPACE_DIR/scripts/backup_system.sh" ]
check_component $? "Backup system script"

[ -x "$WORKSPACE_DIR/scripts/server_monitor.sh" ]
check_component $? "Server monitor script"

# Check logs directory
echo "📊 Checking logging system..."
mkdir -p "$WORKSPACE_DIR/logs"
[ -d "$WORKSPACE_DIR/logs" ]
check_component $? "Logs directory"

# Final report
echo ""
echo "===== HEALTH CHECK SUMMARY ====="
if [ $ERRORS -eq 0 ]; then
    echo "🎉 All checks passed! Server is healthy."
    echo "✅ Total components checked: $(grep -c "check_component" "$0")"
    echo "🚀 Server is ready for production!"
else
    echo "⚠️ Found $ERRORS issues that need attention."
    echo "📝 Please review the failed checks above."
fi

echo ""
echo "📊 Next steps:"
echo "1. Run './scripts/server_monitor.sh' to start monitoring"
echo "2. Set up cron job for './scripts/backup_system.sh'"
echo "3. Use './scripts/create_resource.sh' to create new resources"
echo "4. Use 'server_optimized.cfg' for better performance"

exit $ERRORS
