#!/bin/bash

# Domain Management Script
# List, remove, and manage configured domains

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOMAINS_DIR="$SCRIPT_DIR/../domains"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🌐 Domain Management${NC}"
echo "==================="
echo ""

# Function to list domains
list_domains() {
    echo -e "${BLUE}📋 Configured Domains:${NC}"
    echo ""
    
    if [ ! -d "$DOMAINS_DIR" ] || [ -z "$(ls -A $DOMAINS_DIR 2>/dev/null)" ]; then
        echo -e "${YELLOW}   No domains configured yet.${NC}"
        echo -e "   Run ${GREEN}./setup-domain.sh${NC} to create your first domain."
        return
    fi
    
    for domain_dir in "$DOMAINS_DIR"/*; do
        if [ -d "$domain_dir" ]; then
            local domain=$(basename "$domain_dir")
            local config_file="$domain_dir/config.json"
            
            if [ -f "$config_file" ]; then
                local frontend_port=$(jq -r '.frontend_port' "$config_file" 2>/dev/null || echo "unknown")
                local backend_port=$(jq -r '.backend_port' "$config_file" 2>/dev/null || echo "null")
                local created_at=$(jq -r '.created_at' "$config_file" 2>/dev/null || echo "unknown")
                
                echo -e "   🌐 ${GREEN}$domain${NC}"
                echo -e "      Frontend: localhost:$frontend_port"
                if [ "$backend_port" != "null" ]; then
                    echo -e "      Backend:  localhost:$backend_port"
                fi
                echo -e "      Created:  $created_at"
                echo ""
            else
                echo -e "   🌐 ${GREEN}$domain${NC} (legacy config)"
                echo ""
            fi
        fi
    done
}

# Function to remove a domain
remove_domain() {
    local domain_to_remove="$1"
    
    if [ -z "$domain_to_remove" ]; then
        echo -e "${RED}❌ Please specify a domain to remove.${NC}"
        echo "Usage: $0 remove <domain>"
        return 1
    fi
    
    local domain_dir="$DOMAINS_DIR/$domain_to_remove"
    
    if [ ! -d "$domain_dir" ]; then
        echo -e "${RED}❌ Domain '$domain_to_remove' not found.${NC}"
        return 1
    fi
    
    echo -e "${YELLOW}⚠️  Removing domain: $domain_to_remove${NC}"
    echo ""
    
    # Remove nginx configuration
    if [ -f "/etc/nginx/sites-enabled/$domain_to_remove" ]; then
        sudo rm "/etc/nginx/sites-enabled/$domain_to_remove"
        echo "   ✅ Removed nginx site"
    fi
    
    if [ -f "/etc/nginx/sites-available/$domain_to_remove" ]; then
        sudo rm "/etc/nginx/sites-available/$domain_to_remove"
        echo "   ✅ Removed nginx config"
    fi
    
    # Remove from hosts file
    sudo sed -i "/$domain_to_remove/d" /etc/hosts
    echo "   ✅ Removed from hosts file"
    
    # Remove domain directory
    rm -rf "$domain_dir"
    echo "   ✅ Removed domain files"
    
    # Remove startup script symlink
    local script_name="start-$(echo $domain_to_remove | cut -d. -f1).sh"
    if [ -L "$SCRIPT_DIR/../$script_name" ]; then
        rm "$SCRIPT_DIR/../$script_name"
        echo "   ✅ Removed startup script"
    fi
    
    # Reload nginx
    sudo nginx -t && sudo systemctl reload nginx
    echo "   ✅ Reloaded nginx"
    
    # Restart dnsmasq to update DNS
    sudo systemctl restart dnsmasq
    echo "   ✅ Restarted DNS"
    
    echo ""
    echo -e "${GREEN}✅ Domain '$domain_to_remove' successfully removed!${NC}"
}

# Function to show domain status
show_status() {
    echo -e "${BLUE}📊 System Status:${NC}"
    echo ""
    
    # Check nginx
    if systemctl is-active --quiet nginx; then
        echo -e "   nginx: ${GREEN}✅ Running${NC}"
    else
        echo -e "   nginx: ${RED}❌ Stopped${NC}"
    fi
    
    # Check dnsmasq
    if systemctl is-active --quiet dnsmasq; then
        echo -e "   dnsmasq: ${GREEN}✅ Running${NC}"
    else
        echo -e "   dnsmasq: ${RED}❌ Stopped${NC}"
    fi
    
    # Check local IP
    local ip=$(hostname -I | awk '{print $1}')
    echo -e "   Local IP: ${YELLOW}$ip${NC}"
    
    echo ""
}

# Function to start all services
start_services() {
    echo -e "${BLUE}🚀 Starting services...${NC}"
    echo ""
    
    sudo systemctl start nginx
    sudo systemctl start dnsmasq
    
    echo -e "${GREEN}✅ Services started${NC}"
}

# Function to stop all services
stop_services() {
    echo -e "${BLUE}🛑 Stopping services...${NC}"
    echo ""
    
    sudo systemctl stop nginx
    sudo systemctl stop dnsmasq
    
    echo -e "${GREEN}✅ Services stopped${NC}"
}

# Main menu
case "$1" in
    "list"|"ls"|"")
        list_domains
        ;;
    "remove"|"rm")
        remove_domain "$2"
        ;;
    "status")
        show_status
        ;;
    "start")
        start_services
        ;;
    "stop")
        stop_services
        ;;
    "help"|"-h"|"--help")
        echo "Usage: $0 [command] [options]"
        echo ""
        echo "Commands:"
        echo "  list, ls          List all configured domains (default)"
        echo "  remove <domain>   Remove a domain configuration"
        echo "  status            Show system status"
        echo "  start             Start nginx and dnsmasq services"
        echo "  stop              Stop nginx and dnsmasq services"
        echo "  help              Show this help message"
        ;;
    *)
        echo -e "${RED}❌ Unknown command: $1${NC}"
        echo "Use '$0 help' for available commands."
        exit 1
        ;;
esac