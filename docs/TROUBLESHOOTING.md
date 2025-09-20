# Troubleshooting Guide

This guide helps you diagnose and fix common issues with custom domain setup.

## 🔍 Quick Diagnostics

Run these commands to check your setup:

```bash
# Check if domain resolves to your IP
nslookup myproject.local

# Test nginx is running
sudo systemctl status nginx

# Test dnsmasq is running  
sudo systemctl status dnsmasq

# Check if port 80 is open
sudo ufw status

# Test domain responds
curl -I http://myproject.local
```

## 🚨 Common Issues

### 1. Domain doesn't resolve (nslookup fails)

**Symptoms:**
```bash
$ nslookup myproject.local
** server can't find myproject.local: NXDOMAIN
```

**Solutions:**
```bash
# Check dnsmasq is running
sudo systemctl status dnsmasq

# Restart dnsmasq
sudo systemctl restart dnsmasq

# Check dnsmasq config
sudo nano /etc/dnsmasq.conf

# Verify domain exists
ls -la /etc/nginx/sites-available/
```

**Check dnsmasq logs:**
```bash
sudo journalctl -u dnsmasq -f
```

### 2. Domain resolves but connection refused

**Symptoms:**
```bash
$ curl http://myproject.local
curl: (7) Failed to connect to myproject.local port 80: Connection refused
```

**Solutions:**
```bash
# Check nginx is running
sudo systemctl status nginx

# Restart nginx
sudo systemctl restart nginx

# Check nginx config syntax
sudo nginx -t

# Check what's using port 80
sudo lsof -i :80
```

### 3. "502 Bad Gateway" error

**Symptoms:**
- Domain resolves correctly
- nginx responds but shows 502 error

**Solutions:**
```bash
# Check if your app is running on the target port
curl http://localhost:5173  # or your app's port

# Check nginx error logs
sudo tail -f /var/log/nginx/error.log

# Verify nginx config points to correct port
sudo cat /etc/nginx/sites-available/myproject.local
```

### 4. Works on host machine but not other devices

**Solutions:**
```bash
# Check firewall allows port 80
sudo ufw status
sudo ufw allow 80

# Check nginx binds to all interfaces
sudo netstat -tlnp | grep :80

# Test from another device
# Replace 192.168.1.234 with your machine's IP
curl -H "Host: myproject.local" http://192.168.1.234
```

### 5. systemd-resolved conflicts

**Symptoms:**
```bash
$ sudo systemctl start dnsmasq
Job for dnsmasq.service failed because the control process exited with error code.
```

**Solutions:**
```bash
# Disable systemd-resolved (if safe to do so)
sudo systemctl stop systemd-resolved
sudo systemctl disable systemd-resolved

# Or configure systemd-resolved to not use port 53
sudo mkdir -p /etc/systemd/resolved.conf.d/
echo -e "[Resolve]\nDNSStubListener=no" | sudo tee /etc/systemd/resolved.conf.d/no-stub.conf
sudo systemctl restart systemd-resolved
```

### 6. Router DNS not working

**Symptoms:**
- Works on host machine
- Doesn't work on other devices
- Router configured correctly

**Solutions:**
```bash
# Check dnsmasq is accessible from network
# From another device:
nslookup myproject.local 192.168.1.234

# Allow DNS through firewall
sudo ufw allow 53

# Check dnsmasq binds to all interfaces
sudo netstat -ulnp | grep :53
```

## 🛠️ Advanced Diagnostics

### Check nginx configuration
```bash
# Test config syntax
sudo nginx -t

# Show active sites
sudo nginx -T | grep server_name

# Check nginx access logs
sudo tail -f /var/log/nginx/access.log
```

### Check dnsmasq configuration
```bash
# Show dnsmasq config
sudo dnsmasq --test

# Check what domains dnsmasq knows about
grep "^address=" /etc/dnsmasq.conf
```

### Network connectivity
```bash
# Find your machine's IP
hostname -I

# Test DNS server directly
dig @192.168.1.234 myproject.local

# Check if port 53 is listening
sudo ss -tulnp | grep :53

# Check if port 80 is listening
sudo ss -tulnp | grep :80
```

## 🔧 Recovery Commands

### Reset everything
```bash
# Stop services
sudo systemctl stop nginx dnsmasq

# Remove nginx site configs
sudo rm /etc/nginx/sites-available/myproject.local
sudo rm /etc/nginx/sites-enabled/myproject.local

# Remove dnsmasq entries
sudo sed -i '/myproject.local/d' /etc/dnsmasq.conf

# Remove hosts entries
sudo sed -i '/myproject.local/d' /etc/hosts

# Restart services
sudo systemctl start nginx dnsmasq
```

### Clean reinstall
```bash
# Remove packages
sudo apt remove nginx dnsmasq

# Clean configs
sudo rm -rf /etc/nginx/sites-*
sudo rm /etc/dnsmasq.conf

# Reinstall
sudo apt update
sudo apt install nginx dnsmasq

# Re-run setup
./setup-domain.sh
```

## 📋 Health Check Script

Create this script to quickly check everything:

```bash
#!/bin/bash
# Save as: check-domain-health.sh

DOMAIN="$1"
if [ -z "$DOMAIN" ]; then
    echo "Usage: $0 <domain>"
    exit 1
fi

echo "🔍 Checking domain: $DOMAIN"
echo

# DNS Resolution
echo "1. DNS Resolution:"
if nslookup "$DOMAIN" >/dev/null 2>&1; then
    echo "   ✅ Domain resolves"
else
    echo "   ❌ Domain does not resolve"
fi

# nginx status
echo "2. nginx Service:"
if systemctl is-active --quiet nginx; then
    echo "   ✅ nginx is running"
else
    echo "   ❌ nginx is not running"
fi

# dnsmasq status
echo "3. dnsmasq Service:"
if systemctl is-active --quiet dnsmasq; then
    echo "   ✅ dnsmasq is running"
else
    echo "   ❌ dnsmasq is not running"
fi

# HTTP response
echo "4. HTTP Response:"
if curl -s -o /dev/null -w "%{http_code}" "http://$DOMAIN" | grep -q "200\|502"; then
    echo "   ✅ Domain responds to HTTP"
else
    echo "   ❌ Domain does not respond"
fi

# Firewall
echo "5. Firewall:"
if sudo ufw status | grep -q "80.*ALLOW"; then
    echo "   ✅ Port 80 is open"
else
    echo "   ❌ Port 80 may be blocked"
fi

echo
echo "🏁 Health check complete!"
```

## 📞 Getting Help

If issues persist:

1. **Check logs:**
   ```bash
   sudo journalctl -u nginx -f
   sudo journalctl -u dnsmasq -f
   ```

2. **Test step by step:**
   - Can you resolve the domain? (`nslookup`)
   - Is nginx running? (`systemctl status nginx`)
   - Is your app running? (`curl localhost:PORT`)
   - Is the proxy working? (`curl -v http://domain`)

3. **Common solutions:**
   - Restart services: `sudo systemctl restart nginx dnsmasq`
   - Check configurations: `sudo nginx -t && sudo dnsmasq --test`
   - Verify firewall: `sudo ufw allow 80 && sudo ufw allow 53`

Most issues are resolved by restarting services and checking configurations! 🔧