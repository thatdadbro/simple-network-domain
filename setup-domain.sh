#!/bin/bash

# Simple Network Domain Setup Wizard
# Interactive tool to create custom local domains

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOMAINS_DIR="$SCRIPT_DIR/domains"
TEMPLATES_DIR="$SCRIPT_DIR/templates"
LOCAL_IP=$(hostname -I | awk '{print $1}')

echo -e "${BLUE}🌐 Simple Network Domain Setup Wizard${NC}"
echo "========================================"
echo ""
echo -e "Create custom domains for your local projects"
echo -e "Access your projects with clean URLs like ${GREEN}http://myproject.local${NC}"
echo ""
echo -e "📡 Your local IP: ${YELLOW}$LOCAL_IP${NC}"
echo ""

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    echo -e "${RED}❌ Don't run as root. This script will use sudo when needed.${NC}"
    exit 1
fi

# Function to install dependencies
install_dependencies() {
    echo -e "${BLUE}📦 Installing dependencies...${NC}"
    
    # Update package list
    sudo apt update
    
    # Install required packages
    packages=("nginx" "dnsmasq" "jq")
    for package in "${packages[@]}"; do
        if ! command -v $package &> /dev/null && ! dpkg -l | grep -q "^ii  $package "; then
            echo "   Installing $package..."
            sudo apt install -y $package
        else
            echo "   ✅ $package already installed"
        fi
    done
    
    # Stop conflicting services
    sudo systemctl stop systemd-resolved 2>/dev/null || true
    sudo systemctl disable systemd-resolved 2>/dev/null || true
    
    echo -e "   ${GREEN}✅ Dependencies ready${NC}"
}

# Function to get user input
get_domain_config() {
    echo -e "${BLUE}🔧 Domain Configuration${NC}"
    echo "========================"
    echo ""
    
    # Get domain name
    while true; do
        read -p "🌐 Domain name (e.g., myproject.local): " DOMAIN_NAME
        if [[ $DOMAIN_NAME =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
            break
        else
            echo -e "${RED}❌ Invalid domain format. Use format like 'myproject.local'${NC}"
        fi
    done
    
    # Get frontend port
    while true; do
        read -p "🚀 Frontend port (e.g., 3000, 5173): " FRONTEND_PORT
        if [[ $FRONTEND_PORT =~ ^[0-9]+$ ]] && [ $FRONTEND_PORT -ge 1000 ] && [ $FRONTEND_PORT -le 65535 ]; then
            break
        else
            echo -e "${RED}❌ Invalid port. Use a number between 1000-65535${NC}"
        fi
    done
    
    # Get backend port (optional)
    read -p "🔧 Backend/API port (optional, press Enter to skip): " BACKEND_PORT
    if [[ ! $BACKEND_PORT =~ ^[0-9]*$ ]]; then
        BACKEND_PORT=""
    fi
    
    # Get project directory (optional)
    read -p "📁 Project directory path (optional, press Enter to skip): " PROJECT_DIR
    
    echo ""
    echo -e "${GREEN}✅ Configuration:${NC}"
    echo "   Domain: $DOMAIN_NAME"
    echo "   Frontend: localhost:$FRONTEND_PORT"
    if [ ! -z "$BACKEND_PORT" ]; then
        echo "   Backend: localhost:$BACKEND_PORT"
    fi
    if [ ! -z "$PROJECT_DIR" ]; then
        echo "   Project: $PROJECT_DIR"
    fi
    echo ""
    
    read -p "Continue with this configuration? (y/N): " confirm
    if [[ ! $confirm =~ ^[Yy]$ ]]; then
        echo "Setup cancelled."
        exit 0
    fi
}

# Function to create nginx configuration
create_nginx_config() {
    echo -e "${BLUE}📋 Creating nginx configuration...${NC}"
    
    local domain_dir="$DOMAINS_DIR/$DOMAIN_NAME"
    mkdir -p "$domain_dir"
    
    # Create nginx config from template
    cat > "$domain_dir/nginx.conf" << EOF
server {
    listen 80;
    server_name $DOMAIN_NAME;

    # Frontend proxy
    location / {
        proxy_pass http://localhost:$FRONTEND_PORT;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
        
        # CORS headers for development
        add_header Access-Control-Allow-Origin * always;
        add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
        add_header Access-Control-Allow-Headers "Origin, Content-Type, Accept, Authorization" always;
    }
EOF

    # Add backend proxy if specified
    if [ ! -z "$BACKEND_PORT" ]; then
        cat >> "$domain_dir/nginx.conf" << EOF

    # Backend/API proxy
    location /api {
        proxy_pass http://localhost:$BACKEND_PORT;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        
        # CORS headers for API
        add_header Access-Control-Allow-Origin * always;
        add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
        add_header Access-Control-Allow-Headers "Origin, Content-Type, Accept, Authorization" always;
    }
EOF
    fi

    cat >> "$domain_dir/nginx.conf" << EOF
}
EOF

    # Install nginx config
    sudo cp "$domain_dir/nginx.conf" "/etc/nginx/sites-available/$DOMAIN_NAME"
    sudo ln -sf "/etc/nginx/sites-available/$DOMAIN_NAME" "/etc/nginx/sites-enabled/"
    
    # Test and reload nginx
    sudo nginx -t && sudo systemctl reload nginx
    
    echo -e "   ${GREEN}✅ Nginx configured${NC}"
}

# Function to configure DNS
configure_dns() {
    echo -e "${BLUE}📋 Configuring DNS...${NC}"
    
    # Update hosts file
    if ! grep -q "$DOMAIN_NAME" /etc/hosts; then
        echo "$LOCAL_IP    $DOMAIN_NAME" | sudo tee -a /etc/hosts > /dev/null
    fi
    
    # Configure dnsmasq
    if [ ! -f /etc/dnsmasq.conf.backup ]; then
        sudo cp /etc/dnsmasq.conf /etc/dnsmasq.conf.backup
    fi
    
    # Create or update dnsmasq configuration
    sudo tee /etc/dnsmasq.conf > /dev/null << EOF
# Simple Network Domain DNS Configuration
listen-address=127.0.0.1
listen-address=$LOCAL_IP
server=8.8.8.8
server=8.8.4.4
cache-size=1000
domain-needed
bogus-priv
addn-hosts=/etc/hosts

# Custom domain resolutions
EOF

    # Add all configured domains to dnsmasq
    for domain_dir in "$DOMAINS_DIR"/*; do
        if [ -d "$domain_dir" ]; then
            local domain=$(basename "$domain_dir")
            echo "address=/$domain/$LOCAL_IP" | sudo tee -a /etc/dnsmasq.conf > /dev/null
        fi
    done
    
    # Configure local DNS resolution
    echo "nameserver 127.0.0.1" | sudo tee /etc/resolv.conf > /dev/null
    
    # Start/restart dnsmasq
    sudo systemctl enable dnsmasq
    sudo systemctl restart dnsmasq
    
    echo -e "   ${GREEN}✅ DNS configured${NC}"
}

# Function to configure firewall
configure_firewall() {
    echo -e "${BLUE}📋 Configuring firewall...${NC}"
    
    # Allow HTTP, DNS ports
    sudo ufw allow 80/tcp comment "HTTP for custom domains" 2>/dev/null || true
    sudo ufw allow 53/tcp comment "DNS for custom domains" 2>/dev/null || true
    sudo ufw allow 53/udp comment "DNS for custom domains" 2>/dev/null || true
    
    echo -e "   ${GREEN}✅ Firewall configured${NC}"
}

# Function to create startup script
create_startup_script() {
    echo -e "${BLUE}📋 Creating startup script...${NC}"
    
    local domain_dir="$DOMAINS_DIR/$DOMAIN_NAME"
    local script_name="start-$(echo $DOMAIN_NAME | cut -d. -f1).sh"
    
    cat > "$domain_dir/$script_name" << EOF
#!/bin/bash

# Startup script for $DOMAIN_NAME
# Auto-generated by Simple Network Domain Setup

DOMAIN="$DOMAIN_NAME"
FRONTEND_PORT=$FRONTEND_PORT
EOF

    if [ ! -z "$BACKEND_PORT" ]; then
        echo "BACKEND_PORT=$BACKEND_PORT" >> "$domain_dir/$script_name"
    fi

    if [ ! -z "$PROJECT_DIR" ]; then
        echo "PROJECT_DIR=\"$PROJECT_DIR\"" >> "$domain_dir/$script_name"
    fi

    cat >> "$domain_dir/$script_name" << 'EOF'

echo "🚀 Starting project at http://$DOMAIN"
echo "=================================="
echo ""

# Check if nginx and dnsmasq are running
if ! systemctl is-active --quiet nginx; then
    echo "⚠️  Starting nginx..."
    sudo systemctl start nginx
fi

if ! systemctl is-active --quiet dnsmasq; then
    echo "⚠️  Starting dnsmasq..."
    sudo systemctl start dnsmasq
fi

# Navigate to project directory if specified
if [ ! -z "$PROJECT_DIR" ] && [ -d "$PROJECT_DIR" ]; then
    echo "📁 Switching to project directory: $PROJECT_DIR"
    cd "$PROJECT_DIR"
fi

# Check for package.json and install dependencies
if [ -f "package.json" ]; then
    if [ ! -d "node_modules" ]; then
        echo "📥 Installing dependencies..."
        npm install
    fi
    
    echo "🎯 Starting development server..."
    echo "   Access your project at: http://$DOMAIN"
    echo "   Press Ctrl+C to stop"
    echo ""
    
    # Start with host binding for network access
    npm run dev -- --host 0.0.0.0 --port $FRONTEND_PORT
else
    echo "📋 Manual startup required:"
    echo "   Start your frontend server on port $FRONTEND_PORT"
EOF

    if [ ! -z "$BACKEND_PORT" ]; then
        echo "   Start your backend server on port $BACKEND_PORT" >> "$domain_dir/$script_name"
    fi

    cat >> "$domain_dir/$script_name" << 'EOF'
    echo "   Then access: http://$DOMAIN"
fi
EOF

    chmod +x "$domain_dir/$script_name"
    
    # Create symlink in main directory for easy access
    ln -sf "$domain_dir/$script_name" "$SCRIPT_DIR/$script_name"
    
    echo -e "   ${GREEN}✅ Startup script created: $script_name${NC}"
}

# Function to save configuration
save_config() {
    local domain_dir="$DOMAINS_DIR/$DOMAIN_NAME"
    
    cat > "$domain_dir/config.json" << EOF
{
    "domain": "$DOMAIN_NAME",
    "frontend_port": $FRONTEND_PORT,
    "backend_port": "${BACKEND_PORT:-null}",
    "project_dir": "${PROJECT_DIR:-null}",
    "local_ip": "$LOCAL_IP",
    "created_at": "$(date -Iseconds)"
}
EOF
}

# Function to show completion message
show_completion() {
    echo ""
    echo -e "${GREEN}🎉 Setup Complete!${NC}"
    echo "=================="
    echo ""
    echo -e "${BLUE}📋 What was configured:${NC}"
    echo "   • Custom domain: $DOMAIN_NAME → $LOCAL_IP"
    echo "   • Nginx reverse proxy on port 80"
    echo "   • DNS server for network resolution"
    echo "   • Firewall rules for HTTP and DNS"
    echo ""
    echo -e "${BLUE}🚀 Next steps:${NC}"
    local script_name="start-$(echo $DOMAIN_NAME | cut -d. -f1).sh"
    echo "   1. Start your project: ./$script_name"
    echo "   2. Access from any device: http://$DOMAIN_NAME"
    echo ""
    echo -e "${BLUE}🌐 Network access:${NC}"
    echo "   • This machine: http://$DOMAIN_NAME"
    echo "   • Other devices: Set DNS to $LOCAL_IP or configure router"
    echo ""
    echo -e "${BLUE}📁 Files created:${NC}"
    echo "   • domains/$DOMAIN_NAME/nginx.conf"
    echo "   • domains/$DOMAIN_NAME/$script_name"
    echo "   • domains/$DOMAIN_NAME/config.json"
    echo ""
    echo -e "${YELLOW}💡 Pro tip: Configure your router's DNS to $LOCAL_IP for automatic network-wide access!${NC}"
}

# Main execution
main() {
    # Install dependencies
    install_dependencies
    echo ""
    
    # Get configuration from user
    get_domain_config
    echo ""
    
    # Create all configurations
    create_nginx_config
    configure_dns  
    configure_firewall
    create_startup_script
    save_config
    
    # Show completion message
    show_completion
}

# Run main function
main