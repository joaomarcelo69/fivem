#!/bin/bash

# 🇵🇹 Advanced Testing System for FiveM Server
# Comprehensive testing suite for all Portuguese resources

set -e

echo "🇵🇹 ===== Advanced Testing System ====="

WORKSPACE_DIR="/workspaces/fivem"
TEST_RESULTS_DIR="$WORKSPACE_DIR/test_results"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

log() {
    echo -e "${GREEN}[$(date '+%H:%M:%S')] $1${NC}"
}

warn() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

info() {
    echo -e "${BLUE}[INFO] $1${NC}"
}

# Create test results directory
mkdir -p "$TEST_RESULTS_DIR"

# Test result logging
test_result() {
    local test_name="$1"
    local result="$2"
    local details="$3"
    
    ((TOTAL_TESTS++))
    
    if [ "$result" = "PASS" ]; then
        ((PASSED_TESTS++))
        echo "✅ $test_name: $result" | tee -a "$TEST_RESULTS_DIR/test_$TIMESTAMP.log"
    else
        ((FAILED_TESTS++))
        echo "❌ $test_name: $result - $details" | tee -a "$TEST_RESULTS_DIR/test_$TIMESTAMP.log"
    fi
}

log "Starting comprehensive testing suite..."

# Test 1: Core System Tests
info "🔧 Testing Core System..."

# Test QBCore availability
if [ -f "$WORKSPACE_DIR/fxserver/resources/qb-core/fxmanifest.lua" ]; then
    test_result "QBCore Manifest" "PASS" ""
else
    test_result "QBCore Manifest" "FAIL" "fxmanifest.lua not found"
fi

# Test QBCore exports
if grep -q "GetCoreObject" "$WORKSPACE_DIR/fxserver/resources/qb-core/server/exports.lua"; then
    test_result "QBCore GetCoreObject Export" "PASS" ""
else
    test_result "QBCore GetCoreObject Export" "FAIL" "GetCoreObject export not found"
fi

# Test oxmysql
if [ -f "$WORKSPACE_DIR/fxserver/resources/oxmysql/dist/build.js" ]; then
    test_result "oxmysql Build File" "PASS" ""
else
    test_result "oxmysql Build File" "FAIL" "dist/build.js not found"
fi

if [ -d "$WORKSPACE_DIR/fxserver/resources/oxmysql/web/build" ]; then
    test_result "oxmysql Web Build" "PASS" ""
else
    test_result "oxmysql Web Build" "FAIL" "web/build directory not found"
fi

# Test 2: Portuguese Resources Tests
info "🇵🇹 Testing Portuguese Resources..."

PT_RESOURCES=(
    "pt-core" "pt-shops" "pt-shops-trigger" "pt-police" "pt-hospital" 
    "pt-firefighters" "pt-jobs" "pt-commerce" "pt-housing" "pt-furniture"
    "pt-dispatch" "pt-npcs" "pt-multas" "pt-fisco" "pt-vehicle-docs"
    "pt-placas" "pt-activities" "pt-logistics" "pt-patrols"
    "pt-inspections" "pt-speedcams" "pt-tolls" "pt-iconshot"
    "pt-health" "pt-jobmenu" "pt-inventory-compat" "pt-shops-debug"
)

for resource in "${PT_RESOURCES[@]}"; do
    if [ -d "$WORKSPACE_DIR/resources/$resource" ]; then
        # Check for fxmanifest.lua
        if [ -f "$WORKSPACE_DIR/resources/$resource/fxmanifest.lua" ]; then
            test_result "PT Resource: $resource" "PASS" ""
            
            # Check for required dependencies
            if grep -q "qb-core" "$WORKSPACE_DIR/resources/$resource/fxmanifest.lua"; then
                test_result "PT Resource $resource - QBCore Dependency" "PASS" ""
            else
                test_result "PT Resource $resource - QBCore Dependency" "FAIL" "QBCore dependency not found"
            fi
        else
            test_result "PT Resource: $resource" "FAIL" "fxmanifest.lua missing"
        fi
    else
        test_result "PT Resource: $resource" "FAIL" "Resource directory not found"
    fi
done

# Test 3: Configuration Tests
info "⚙️ Testing Configuration..."

# Test server.cfg
if [ -f "$WORKSPACE_DIR/server.cfg" ]; then
    test_result "Main Server Config" "PASS" ""
    
    # Check for essential resources
    essential_resources=("oxmysql" "qb-core" "pt-shops")
    for resource in "${essential_resources[@]}"; do
        if grep -q "ensure $resource" "$WORKSPACE_DIR/server.cfg"; then
            test_result "Server Config - $resource ensure" "PASS" ""
        else
            test_result "Server Config - $resource ensure" "FAIL" "Resource not ensured in server.cfg"
        fi
    done
else
    test_result "Main Server Config" "FAIL" "server.cfg not found"
fi

# Test optimized config
if [ -f "$WORKSPACE_DIR/server_optimized.cfg" ]; then
    test_result "Optimized Server Config" "PASS" ""
else
    test_result "Optimized Server Config" "FAIL" "server_optimized.cfg not found"
fi

# Test 4: Database Tests
info "🗄️ Testing Database Configuration..."

# Check for database config files
if [ -f "$WORKSPACE_DIR/server-data/mysql.example" ]; then
    test_result "Database Config Example" "PASS" ""
else
    test_result "Database Config Example" "FAIL" "mysql.example not found"
fi

# Check for SQL migration files
if [ -f "$WORKSPACE_DIR/scripts/db_optimize.sql" ]; then
    test_result "Database Optimization Script" "PASS" ""
else
    test_result "Database Optimization Script" "FAIL" "db_optimize.sql not found"
fi

# Test 5: Monitoring and Maintenance Tests
info "📊 Testing Monitoring and Maintenance..."

# Test monitoring scripts
monitoring_scripts=(
    "server_monitor.sh" "performance_monitor.sh" "backup_system.sh" 
    "health_check.sh" "create_resource.sh" "database_migration.sh"
)

for script in "${monitoring_scripts[@]}"; do
    if [ -f "$WORKSPACE_DIR/scripts/$script" ] && [ -x "$WORKSPACE_DIR/scripts/$script" ]; then
        test_result "Monitoring Script: $script" "PASS" ""
    else
        test_result "Monitoring Script: $script" "FAIL" "Script not found or not executable"
    fi
done

# Test logs directory
if [ -d "$WORKSPACE_DIR/logs" ]; then
    test_result "Logs Directory" "PASS" ""
else
    test_result "Logs Directory" "FAIL" "Logs directory not found"
fi

# Test 6: Security and Performance Tests
info "🔒 Testing Security and Performance..."

# Check for sensitive files
sensitive_patterns=("password" "secret" "key" "token")
security_issues=0

for pattern in "${sensitive_patterns[@]}"; do
    if grep -r -i "$pattern" "$WORKSPACE_DIR/server.cfg" "$WORKSPACE_DIR/server-data/" 2>/dev/null | grep -v "changeme\|example\|YOUR_" >/dev/null; then
        ((security_issues++))
    fi
done

if [ $security_issues -eq 0 ]; then
    test_result "Security Configuration" "PASS" ""
else
    test_result "Security Configuration" "FAIL" "$security_issues potential security issues found"
fi

# Test resource load order
if grep -q "ensure oxmysql" "$WORKSPACE_DIR/server.cfg" && grep -q "ensure qb-core" "$WORKSPACE_DIR/server.cfg"; then
    # Check if oxmysql comes before qb-core
    if grep -n "ensure oxmysql" "$WORKSPACE_DIR/server.cfg" | cut -d: -f1 | head -1 | xargs -I {} sh -c 'line1={}; grep -n "ensure qb-core" "'$WORKSPACE_DIR'/server.cfg" | cut -d: -f1 | head -1 | xargs -I {} sh -c "if [ $line1 -lt {} ]; then exit 0; else exit 1; fi"'; then
        test_result "Resource Load Order" "PASS" ""
    else
        test_result "Resource Load Order" "FAIL" "oxmysql should load before qb-core"
    fi
else
    test_result "Resource Load Order" "FAIL" "Essential resources not found in server.cfg"
fi

# Test 7: Integration Tests
info "🔗 Testing Integration..."

# Test resource dependencies
dependency_errors=0

for resource_dir in "$WORKSPACE_DIR/resources"/*; do
    if [ -d "$resource_dir" ] && [ -f "$resource_dir/fxmanifest.lua" ]; then
        resource_name=$(basename "$resource_dir")
        
        # Check if dependencies exist
        while read -r dep; do
            if [ -n "$dep" ] && [ "$dep" != "qb-core" ] && [ "$dep" != "oxmysql" ]; then
                if [ ! -d "$WORKSPACE_DIR/resources/$dep" ] && [ ! -d "$WORKSPACE_DIR/fxserver/resources/$dep" ]; then
                    ((dependency_errors++))
                fi
            fi
        done < <(grep -o "'[^']*'" "$resource_dir/fxmanifest.lua" | tr -d "'" | grep -E "^[a-zA-Z0-9-_]+$" || true)
    fi
done

if [ $dependency_errors -eq 0 ]; then
    test_result "Resource Dependencies" "PASS" ""
else
    test_result "Resource Dependencies" "FAIL" "$dependency_errors missing dependencies found"
fi

# Test 8: Performance Benchmarks
info "⚡ Running Performance Benchmarks..."

# Test file system performance
start_time=$(date +%s.%N)
find "$WORKSPACE_DIR" -name "*.lua" | head -100 | xargs grep -l "QBCore" >/dev/null 2>&1
end_time=$(date +%s.%N)
search_time=$(echo "$end_time - $start_time" | bc -l)

if (( $(echo "$search_time < 5.0" | bc -l) )); then
    test_result "File System Performance" "PASS" "Search completed in ${search_time}s"
else
    test_result "File System Performance" "FAIL" "Search took ${search_time}s (should be < 5s)"
fi

# Test configuration parsing
start_time=$(date +%s.%N)
for i in {1..10}; do
    grep -c "ensure" "$WORKSPACE_DIR/server.cfg" >/dev/null 2>&1
done
end_time=$(date +%s.%N)
config_time=$(echo "$end_time - $start_time" | bc -l)

if (( $(echo "$config_time < 1.0" | bc -l) )); then
    test_result "Configuration Parsing Performance" "PASS" "10 parses in ${config_time}s"
else
    test_result "Configuration Parsing Performance" "FAIL" "10 parses took ${config_time}s (should be < 1s)"
fi

# Generate comprehensive test report
log "📄 Generating comprehensive test report..."

REPORT_FILE="$TEST_RESULTS_DIR/comprehensive_report_$TIMESTAMP.html"

cat > "$REPORT_FILE" << EOF
<!DOCTYPE html>
<html>
<head>
    <title>🇵🇹 RP Portugal - Test Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        .header { background: #2c3e50; color: white; padding: 20px; border-radius: 8px; }
        .summary { background: white; padding: 20px; margin: 20px 0; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .pass { color: #27ae60; font-weight: bold; }
        .fail { color: #e74c3c; font-weight: bold; }
        .section { background: white; margin: 20px 0; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .metric { display: inline-block; margin: 10px; padding: 10px; background: #ecf0f1; border-radius: 4px; }
        .progress-bar { width: 100%; background: #ecf0f1; border-radius: 4px; height: 20px; margin: 10px 0; }
        .progress-fill { height: 100%; background: linear-gradient(to right, #27ae60, #2ecc71); border-radius: 4px; transition: width 0.3s; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🇵🇹 RP Portugal - Comprehensive Test Report</h1>
        <p>Generated: $(date)</p>
        <p>Server Version: FiveM QBCore Portuguese Edition</p>
    </div>

    <div class="summary">
        <h2>📊 Test Summary</h2>
        <div class="metric">
            <strong>Total Tests:</strong> $TOTAL_TESTS
        </div>
        <div class="metric">
            <strong class="pass">Passed:</strong> $PASSED_TESTS
        </div>
        <div class="metric">
            <strong class="fail">Failed:</strong> $FAILED_TESTS
        </div>
        <div class="metric">
            <strong>Success Rate:</strong> $(echo "scale=1; $PASSED_TESTS * 100 / $TOTAL_TESTS" | bc -l)%
        </div>
        
        <div class="progress-bar">
            <div class="progress-fill" style="width: $(echo "scale=1; $PASSED_TESTS * 100 / $TOTAL_TESTS" | bc -l)%"></div>
        </div>
    </div>

    <div class="section">
        <h2>📋 Detailed Test Results</h2>
        <pre>$(cat "$TEST_RESULTS_DIR/test_$TIMESTAMP.log")</pre>
    </div>

    <div class="section">
        <h2>🎯 Recommendations</h2>
        <ul>
EOF

# Add recommendations based on test results
if [ $FAILED_TESTS -gt 0 ]; then
    echo "            <li>⚠️ $FAILED_TESTS tests failed. Review the detailed results above.</li>" >> "$REPORT_FILE"
fi

if [ $PASSED_TESTS -eq $TOTAL_TESTS ]; then
    echo "            <li>🎉 All tests passed! Server is ready for production.</li>" >> "$REPORT_FILE"
fi

cat >> "$REPORT_FILE" << EOF
            <li>🔄 Run tests regularly with: ./scripts/advanced_testing.sh</li>
            <li>📊 Monitor performance with: ./scripts/server_monitor.sh</li>
            <li>💾 Create backups with: ./scripts/backup_system.sh</li>
        </ul>
    </div>

    <div class="section">
        <h2>🚀 Performance Metrics</h2>
        <p><strong>File System Performance:</strong> ${search_time}s for resource search</p>
        <p><strong>Configuration Performance:</strong> ${config_time}s for config parsing</p>
        <p><strong>Resource Count:</strong> $(ls -1 "$WORKSPACE_DIR/resources" | wc -l) Portuguese resources</p>
    </div>
</body>
</html>
EOF

# Final summary
echo ""
echo "🎉 ===== TESTING COMPLETED ====="
echo ""
echo "📊 Test Results:"
echo "   Total Tests: $TOTAL_TESTS"
echo "   Passed: $PASSED_TESTS"
echo "   Failed: $FAILED_TESTS"
echo "   Success Rate: $(echo "scale=1; $PASSED_TESTS * 100 / $TOTAL_TESTS" | bc -l)%"
echo ""

if [ $FAILED_TESTS -eq 0 ]; then
    echo "🎉 All tests passed! Server is production-ready!"
    exit 0
else
    echo "⚠️ $FAILED_TESTS tests failed. Please review the issues above."
    echo "📄 Detailed report: $REPORT_FILE"
    exit 1
fi