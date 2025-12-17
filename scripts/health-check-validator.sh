#!/bin/bash
# ShopSphere Health Check Validator
# Validates that all health check endpoints are responding correctly

echo "=============================================="
echo "ShopSphere Health Check Validator"
echo "=============================================="
echo ""

# Check if instance IPs are provided
if [ "$#" -lt 3 ]; then
    echo "Usage: ./health-check-validator.sh <M1-IP> <M2-IP> <M3-IP>"
    echo "Example: ./health-check-validator.sh 54.1.2.3 54.4.5.6 54.7.8.9"
    exit 1
fi

M1_IP=$1
M2_IP=$2
M3_IP=$3

echo "Instance IPs:"
echo "  M1 (Electronics): $M1_IP"
echo "  M2 (Fashion): $M2_IP"
echo "  M3 (Home): $M3_IP"
echo ""

# Function to check health endpoint
check_health() {
    local ip=$1
    local path=$2
    local name=$3
    
    response=$(curl -s -o /dev/null -w "%{http_code}" "http://$ip$path" 2>/dev/null)
    
    if [ "$response" == "200" ]; then
        echo "✅ $name: $path - HTTP $response (Healthy)"
    else
        echo "❌ $name: $path - HTTP $response (Unhealthy)"
    fi
}

echo "Checking Health Endpoints..."
echo "-------------------------------------------"

# M1 Health Checks
check_health $M1_IP "/" "M1 Root"
check_health $M1_IP "/electronics/index.html" "M1 Electronics"
check_health $M1_IP "/mobile/index.html" "M1 Mobile"

echo ""

# M2 Health Checks
check_health $M2_IP "/" "M2 Root"
check_health $M2_IP "/fashion/index.html" "M2 Fashion"
check_health $M2_IP "/men/index.html" "M2 Men"

echo ""

# M3 Health Checks
check_health $M3_IP "/" "M3 Root"
check_health $M3_IP "/home/index.html" "M3 Home"
check_health $M3_IP "/kitchen/index.html" "M3 Kitchen"

echo ""
echo "=============================================="
echo "Health Check Validation Complete!"
echo "=============================================="
