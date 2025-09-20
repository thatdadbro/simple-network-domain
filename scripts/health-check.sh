#!/bin/bash

# Health check and troubleshooting script for simple-network-domain
# Usage: ./scripts/health-check.sh [domain]

DOMAIN="$1"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    local status=$1
    local message=$2
    if [ "$status" = "OK" ]; then
        echo -e "   ${GREEN}✅${NC} $message"
    elif [ "$status" = "ERROR" ]; then
        echo -e "   ${RED}❌${NC} $message"
    elif [ "$status" = "WARNING" ]; then
        echo -e "   ${YELLOW}⚠️${NC} $message"
    else
        echo -e "   ${BLUE}ℹ️${NC} $message"
    fi
}

# Function to check service status
check_service() {
    local service=$1
    if systemctl is-active --quiet "$service"; then
        print_status "OK" "$service is running"
        return 0
    else
        print_status "ERROR" "$service is not running"
        return 1
    fi
}

# Function to check port
check_port() {
    local port=$1
    local service=$2
    if sudo lsof -i ":$port" >/dev/null 2>&1; then
        print_status "OK" "Port $port is open ($service)"
        return 0
    else
        print_status "ERROR" "Port $port is not open ($service)"
        return 1
    fi
}

# Function to test domain resolution
test_dns() {
    local domain=$1
    if nslookup "$domain" >/dev/null 2>&1; then
        local ip=$(nslookup "$domain" | grep "Address:" | tail -1 | awk '{print $2}')
        print_status "OK" "Domain $domain resolves to $ip"
        return 0
    else
        print_status "ERROR" "Domain $domain does not resolve"
        return 1
    fi
}

# Function to test HTTP response
test_http() {
    local domain=$1
    local response_code=$(curl -s -o /dev/null -w "%{http_code}" "http://$domain" 2>/dev/null)
    if [ "$response_code" = "200" ]; then
        print_status "OK" "HTTP request successful (200 OK)"
        return 0
    elif [ "$response_code" = "502" ]; then
        print_status "WARNING" "HTTP proxy working but backend not running (502 Bad Gateway)"
        return 1
    elif [ -n "$response_code" ]; then
        print_status "WARNING" "HTTP request returned code: $response_code"
        return 1
    else
        print_status "ERROR" "No HTTP response from $domain"
        return 1
    fi
}

# Main health check function
main() {
    echo -e "${BLUE}🔍 Simple Network Domain - Health Check${NC}"
    echo "=================================================="
    
    if [ -n "$DOMAIN" ]; then
        echo -e "${BLUE}Domain:${NC} $DOMAIN"
    else
        echo -e "${YELLOW}No domain specified - checking overall system health${NC}"
    fi
    echo
    
    # Check required services
    echo -e "${BLUE}1. Service Status:${NC}"
    nginx_ok=$(check_service nginx; echo $?)
    dnsmasq_ok=$(check_service dnsmasq; echo $?)
    echo
    
    # Check required ports
    echo -e "${BLUE}2. Port Status:${NC}"
    port80_ok=$(check_port 80 "nginx"; echo $?)
    port53_ok=$(check_port 53 "dnsmasq"; echo $?)
    echo
    
    # Check firewall
    echo -e "${BLUE}3. Firewall Status:${NC}"
    if sudo ufw status | grep -q "80.*ALLOW"; then
        print_status "OK" "Port 80 is allowed through firewall"
        firewall80_ok=0
    else
        print_status "ERROR" "Port 80 may be blocked by firewall"
        firewall80_ok=1
    fi
    
    if sudo ufw status | grep -q "53.*ALLOW"; then
        print_status "OK" "Port 53 is allowed through firewall"
        firewall53_ok=0
    else
        print_status "WARNING" "Port 53 may be blocked by firewall (needed for network DNS)"
        firewall53_ok=1
    fi
    echo
    
    # Test specific domain if provided
    if [ -n "$DOMAIN" ]; then
        echo -e "${BLUE}4. Domain Testing:${NC}"
        dns_ok=$(test_dns "$DOMAIN"; echo $?)
        http_ok=$(test_http "$DOMAIN"; echo $?)
        echo
    fi
    
    # Check for common issues
    echo -e "${BLUE}5. Common Issues:${NC}"
    
    # Check for systemd-resolved conflict
    if systemctl is-active --quiet systemd-resolved; then
        print_status "WARNING" "systemd-resolved is running (may conflict with dnsmasq)"
        echo -e "     ${YELLOW}Consider disabling:${NC} sudo systemctl disable systemd-resolved"
    else
        print_status "OK" "No systemd-resolved conflict"
    fi
    
    # Check nginx configuration
    if sudo nginx -t >/dev/null 2>&1; then
        print_status "OK" "nginx configuration is valid"
    else
        print_status "ERROR" "nginx configuration has errors"
        echo -e "     ${YELLOW}Check with:${NC} sudo nginx -t"
    fi
    
    # Check dnsmasq configuration
    if sudo dnsmasq --test >/dev/null 2>&1; then
        print_status "OK" "dnsmasq configuration is valid"
    else
        print_status "ERROR" "dnsmasq configuration has errors"
        echo -e "     ${YELLOW}Check with:${NC} sudo dnsmasq --test"
    fi
    echo
    
    # Summary
    echo -e "${BLUE}6. Summary:${NC}"
    total_issues=0
    
    if [ "$nginx_ok" -ne 0 ]; then ((total_issues++)); fi
    if [ "$dnsmasq_ok" -ne 0 ]; then ((total_issues++)); fi
    if [ "$port80_ok" -ne 0 ]; then ((total_issues++)); fi
    if [ "$port53_ok" -ne 0 ]; then ((total_issues++)); fi
    if [ "$firewall80_ok" -ne 0 ]; then ((total_issues++)); fi
    
    if [ -n "$DOMAIN" ]; then
        if [ "$dns_ok" -ne 0 ]; then ((total_issues++)); fi
        if [ "$http_ok" -ne 0 ]; then ((total_issues++)); fi
    fi
    
    if [ "$total_issues" -eq 0 ]; then
        print_status "OK" "All systems operational! 🎉"
    else
        print_status "ERROR" "$total_issues issue(s) found"
        echo
        echo -e "${YELLOW}💡 Quick fixes:${NC}"
        echo "   • Restart services: sudo systemctl restart nginx dnsmasq"
        echo "   • Check firewall: sudo ufw allow 80 && sudo ufw allow 53"
        echo "   • View logs: sudo journalctl -u nginx -f"
        echo "   • Full troubleshooting: see docs/TROUBLESHOOTING.md"
    fi
}

# Show usage if no domain provided and in interactive mode
if [ -z "$DOMAIN" ] && [ -t 1 ]; then
    echo "Usage: $0 [domain]"
    echo "Example: $0 myproject.local"
    echo
    echo "Running system-wide health check..."
    echo
fi

main