#!/bin/bash
# ShopSphere ALB Path-Based Routing Test Script
# Usage: ./test-routing.sh <ALB-DNS-NAME>

ALB_DNS=$1

if [ -z "$ALB_DNS" ]; then
    echo "Usage: ./test-routing.sh <ALB-DNS-NAME>"
    echo "Example: ./test-routing.sh shopsphere-alb-123456.us-east-1.elb.amazonaws.com"
    exit 1
fi

echo "=============================================="
echo "ShopSphere ALB Path-Based Routing Test"
echo "ALB: $ALB_DNS"
echo "=============================================="
echo ""

# Test Electronics path
echo "🔌 Testing /electronics/ (Expected: M1 - Zone A)"
curl -s "http://$ALB_DNS/electronics/" | grep -o "Instance.*Zone [A-C])" || echo "FAILED"
echo ""

# Test Mobile path
echo "📱 Testing /mobile/ (Expected: M1 - Zone A)"
curl -s "http://$ALB_DNS/mobile/" | grep -o "Instance.*Zone [A-C])" || echo "FAILED"
echo ""

# Test Fashion path
echo "👗 Testing /fashion/ (Expected: M2 - Zone B)"
curl -s "http://$ALB_DNS/fashion/" | grep -o "Instance.*Zone [A-C])" || echo "FAILED"
echo ""

# Test Men path
echo "👔 Testing /men/ (Expected: M2 - Zone B)"
curl -s "http://$ALB_DNS/men/" | grep -o "Instance.*Zone [A-C])" || echo "FAILED"
echo ""

# Test Home path
echo "🏠 Testing /home/ (Expected: M3 - Zone C)"
curl -s "http://$ALB_DNS/home/" | grep -o "Instance.*Zone [A-C])" || echo "FAILED"
echo ""

# Test Kitchen path
echo "🍳 Testing /kitchen/ (Expected: M3 - Zone C)"
curl -s "http://$ALB_DNS/kitchen/" | grep -o "Instance.*Zone [A-C])" || echo "FAILED"
echo ""

# Test Default path (round-robin)
echo "🔄 Testing / (Default - Round Robin across M1, M2, M3)"
echo "Making 6 requests to verify distribution:"
for i in {1..6}; do
    result=$(curl -s "http://$ALB_DNS/" | grep -o "Instance M[1-3]")
    echo "  Request $i: $result"
done
echo ""

echo "=============================================="
echo "Test Complete!"
echo "=============================================="
