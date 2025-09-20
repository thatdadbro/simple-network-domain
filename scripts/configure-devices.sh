#!/bin/bash

# Auto-configuration script for network devices
# Helps set up DNS settings on various devices automatically

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get machine's IP address
get_machine_ip() {
    # Try to get IP from primary network interface
    hostname -I | awk '{print $1}'
}

# Generate QR code for easy mobile setup
generate_qr_code() {
    local ip=$1
    local dns_config="DNS1=$ip,DNS2=8.8.8.8"
    
    echo -e "${BLUE}📱 Mobile Device Setup:${NC}"
    echo "1. Scan this QR code with your phone"
    echo "2. Configure WiFi DNS settings with these values"
    echo
    
    # Check if qrencode is available
    if command -v qrencode >/dev/null 2>&1; then
        echo "$dns_config" | qrencode -t ANSIUTF8
    else
        echo -e "${YELLOW}QR code generation requires qrencode:${NC}"
        echo "sudo apt install qrencode"
    fi
    
    echo
    echo -e "${BLUE}Manual Setup:${NC}"
    echo "Primary DNS: $ip"
    echo "Secondary DNS: 8.8.8.8"
}

# Generate device-specific instructions
generate_device_instructions() {
    local ip=$1
    
    echo -e "${BLUE}📋 Device-Specific Setup Instructions:${NC}"
    echo "=================================================="
    echo
    
    echo -e "${GREEN}Android:${NC}"
    echo "1. Settings → WiFi → Long press your network → Modify"
    echo "2. Advanced Options → IP Settings → Static"
    echo "3. DNS 1: $ip"
    echo "4. DNS 2: 8.8.8.8"
    echo "5. Save"
    echo
    
    echo -e "${GREEN}iOS:${NC}"
    echo "1. Settings → WiFi → Info (i) next to your network"
    echo "2. Configure DNS → Manual"
    echo "3. Add Server: $ip"
    echo "4. Add Server: 8.8.8.8"
    echo "5. Save"
    echo
    
    echo -e "${GREEN}Windows:${NC}"
    echo "1. Control Panel → Network and Internet → Network Connections"
    echo "2. Right-click WiFi → Properties"
    echo "3. Internet Protocol Version 4 (TCP/IPv4) → Properties"
    echo "4. Use the following DNS server addresses:"
    echo "   Preferred: $ip"
    echo "   Alternate: 8.8.8.8"
    echo "5. OK"
    echo
    
    echo -e "${GREEN}macOS:${NC}"
    echo "1. System Preferences → Network"
    echo "2. Select WiFi → Advanced"
    echo "3. DNS tab → Add (+) button"
    echo "4. Add: $ip"
    echo "5. Add: 8.8.8.8"
    echo "6. OK → Apply"
    echo
    
    echo -e "${GREEN}Linux:${NC}"
    echo "1. Network Manager → Edit connection"
    echo "2. IPv4 Settings → Automatic (DHCP) addresses only"
    echo "3. DNS servers: $ip,8.8.8.8"
    echo "4. Save"
}

# Generate router configuration script
generate_router_script() {
    local ip=$1
    
    cat > router-config.sh << EOF
#!/bin/bash
# Router configuration helper script
# This script provides commands to configure common routers

IP="$ip"

echo "🏠 Router Configuration Commands"
echo "================================="
echo
echo "These commands configure your router to automatically provide"
echo "DNS settings to all devices on your network."
echo
echo "⚠️  WARNING: These are examples. Router interfaces vary!"
echo "    Always backup your router settings before making changes."
echo
echo "📋 Common Router Access:"
echo "• Web Interface: http://192.168.1.1 or http://192.168.0.1"
echo "• Username/Password: Often admin/admin or admin/password"
echo "• Check router label for defaults"
echo
echo "🔧 DHCP DNS Configuration:"
echo "Look for: 'DHCP Settings', 'DNS Settings', or 'LAN Settings'"
echo "Set Primary DNS: \$IP"
echo "Set Secondary DNS: 8.8.8.8"
echo
echo "📱 Router-Specific Examples:"
echo
echo "Netgear:"
echo "• Advanced → Setup → LAN Setup"
echo "• Use These DNS Servers: \$IP, 8.8.8.8"
echo
echo "Linksys:"
echo "• Smart Wi-Fi Tools → Internet"
echo "• Static DNS 1: \$IP"
echo "• Static DNS 2: 8.8.8.8"
echo
echo "ASUS:"
echo "• Advanced Settings → LAN → DHCP Server"
echo "• DNS Server 1: \$IP"
echo "• DNS Server 2: 8.8.8.8"
echo
echo "TP-Link:"
echo "• Advanced → Network → Internet"
echo "• Primary DNS: \$IP"
echo "• Secondary DNS: 8.8.8.8"
echo
echo "🔄 After Configuration:"
echo "1. Save router settings"
echo "2. Reboot router"
echo "3. Restart devices (or wait for DHCP renewal)"
echo "4. Test: nslookup myproject.local"
EOF
    
    chmod +x router-config.sh
    echo -e "${GREEN}📝 Generated router-config.sh${NC}"
    echo "Run: ./router-config.sh for router setup instructions"
}

# Create network test script
create_network_test() {
    local ip=$1
    
    cat > test-network-dns.sh << EOF
#!/bin/bash
# Network DNS test script

IP="$ip"
TEST_DOMAIN="test.local"

echo "🧪 Testing Network DNS Configuration"
echo "====================================="
echo

# Test from this machine
echo "1. Testing from this machine:"
if nslookup \$TEST_DOMAIN \$IP >/dev/null 2>&1; then
    echo "   ✅ DNS server responds locally"
else
    echo "   ❌ DNS server not responding locally"
fi

# Test network accessibility
echo "2. Testing network accessibility:"
if nc -z -w3 \$IP 53 2>/dev/null; then
    echo "   ✅ DNS port (53) is accessible"
else
    echo "   ❌ DNS port (53) is not accessible"
fi

if nc -z -w3 \$IP 80 2>/dev/null; then
    echo "   ✅ HTTP port (80) is accessible"
else
    echo "   ❌ HTTP port (80) is not accessible"
fi

# Instructions for testing from other devices
echo
echo "3. Test from other devices:"
echo "   Run on another device: nslookup mydomain.local \$IP"
echo "   Expected result: Should resolve to \$IP"
echo
echo "4. Test HTTP access:"
echo "   Open browser on any device: http://mydomain.local"
echo "   (Replace 'mydomain.local' with your actual domain)"
echo

# Firewall check
echo "5. Firewall status:"
if sudo ufw status | grep -q "53.*ALLOW"; then
    echo "   ✅ DNS port allowed in firewall"
else
    echo "   ⚠️  DNS port may be blocked (run: sudo ufw allow 53)"
fi

if sudo ufw status | grep -q "80.*ALLOW"; then
    echo "   ✅ HTTP port allowed in firewall"
else
    echo "   ⚠️  HTTP port may be blocked (run: sudo ufw allow 80)"
fi
EOF
    
    chmod +x test-network-dns.sh
    echo -e "${GREEN}📝 Generated test-network-dns.sh${NC}"
    echo "Run: ./test-network-dns.sh to test network configuration"
}

# Main function
main() {
    echo -e "${BLUE}🌐 Network Device Auto-Configuration${NC}"
    echo "=================================================="
    echo
    
    local machine_ip=$(get_machine_ip)
    if [ -z "$machine_ip" ]; then
        echo -e "${RED}❌ Could not determine machine IP address${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}Machine IP:${NC} $machine_ip"
    echo
    
    # Check if services are running
    if ! systemctl is-active --quiet dnsmasq; then
        echo -e "${YELLOW}⚠️  Warning: dnsmasq is not running${NC}"
        echo "Start with: sudo systemctl start dnsmasq"
        echo
    fi
    
    if ! systemctl is-active --quiet nginx; then
        echo -e "${YELLOW}⚠️  Warning: nginx is not running${NC}"
        echo "Start with: sudo systemctl start nginx"
        echo
    fi
    
    # Generate all configuration helpers
    generate_qr_code "$machine_ip"
    echo
    generate_device_instructions "$machine_ip"
    echo
    generate_router_script "$machine_ip"
    echo
    create_network_test "$machine_ip"
    echo
    
    echo -e "${BLUE}🎯 Quick Setup Options:${NC}"
    echo "1. 📱 Mobile: Use QR code or manual DNS settings above"
    echo "2. 🏠 Router: Run ./router-config.sh for automatic network-wide setup"
    echo "3. 💻 Per-device: Follow device-specific instructions above"
    echo "4. 🧪 Test: Run ./test-network-dns.sh to verify configuration"
    echo
    echo -e "${GREEN}✨ After setup, all devices will automatically resolve your custom domains!${NC}"
}

main