# Setup Guide

Complete step-by-step guide for setting up custom domains for your development projects.

## 🎯 What This Does

Transform this:
```
❌ http://localhost:5173
```

Into this:
```
✅ http://myproject.local
```

And make it accessible from **any device** on your network - phones, tablets, other computers!

## 🚀 Quick Start

```bash
# 1. Clone or download this project
git clone <repository-url> simple-network-domain
cd simple-network-domain

# 2. Run the setup wizard
./setup-domain.sh

# 3. Follow the prompts to configure your domain
```

That's it! Your custom domain will be accessible network-wide.

## 📋 Prerequisites

- **Linux machine** (Ubuntu, Debian, Linux Mint, etc.)
- **sudo access** (admin privileges)
- **Development project** running on a port (e.g., 3000, 5173, 8080)
- **Network access** (WiFi or Ethernet)

## 🛠️ Manual Setup

If you prefer to understand each step:

### Step 1: Install Dependencies

```bash
# Update package lists
sudo apt update

# Install nginx (web server/reverse proxy)
sudo apt install nginx

# Install dnsmasq (DNS server)
sudo apt install dnsmasq
```

### Step 2: Configure DNS Resolution

```bash
# Stop conflicting service (if exists)
sudo systemctl stop systemd-resolved
sudo systemctl disable systemd-resolved

# Configure dnsmasq
sudo nano /etc/dnsmasq.conf
```

Add to dnsmasq.conf:
```
# Listen on all interfaces
listen-address=0.0.0.0

# Set domain resolution
address=/myproject.local/192.168.1.234

# Use Google DNS for other queries
server=8.8.8.8
server=8.8.4.4
```

### Step 3: Configure nginx Reverse Proxy

```bash
# Create nginx site configuration
sudo nano /etc/nginx/sites-available/myproject.local
```

Add nginx configuration:
```nginx
server {
    listen 80;
    server_name myproject.local;

    location / {
        proxy_pass http://localhost:5173;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
```

### Step 4: Enable and Start Services

```bash
# Enable nginx site
sudo ln -s /etc/nginx/sites-available/myproject.local /etc/nginx/sites-enabled/

# Test nginx configuration
sudo nginx -t

# Configure firewall
sudo ufw allow 80
sudo ufw allow 53

# Start services
sudo systemctl restart nginx
sudo systemctl restart dnsmasq
sudo systemctl enable nginx
sudo systemctl enable dnsmasq
```

### Step 5: Add Local Resolution

```bash
# Add to hosts file for local resolution
echo "192.168.1.234 myproject.local" | sudo tee -a /etc/hosts
```

## 🧪 Testing Your Setup

### Test DNS Resolution
```bash
# Should return your machine's IP
nslookup myproject.local
```

### Test HTTP Access
```bash
# Should return HTTP response (200 or 502)
curl -I http://myproject.local
```

### Test from Another Device
1. Connect phone/tablet to same WiFi
2. Open browser and go to `http://myproject.local`
3. Should see your development project

## 🌐 Network-Wide Access (Router Setup)

For automatic domain resolution on ALL network devices:

### Option 1: Router Configuration
1. Access router admin panel (usually `192.168.1.1`)
2. Find "DNS Settings" or "DHCP Settings"
3. Set Primary DNS to your machine's IP: `192.168.1.234`
4. Set Secondary DNS to: `8.8.8.8`
5. Save and reboot router

### Option 2: Per-Device Setup
Configure DNS manually on each device:
- **Android/iOS:** WiFi → Advanced → DNS → `192.168.1.234`
- **Windows:** Network Settings → Adapter Options → IPv4 Properties → DNS
- **macOS:** Network → WiFi → Advanced → DNS

See [ROUTER.md](ROUTER.md) for detailed router-specific instructions.

## 🔧 Managing Domains

### Add New Domain
```bash
./setup-domain.sh
```

### List Active Domains
```bash
./scripts/manage-domains.sh list
```

### Remove Domain
```bash
./scripts/manage-domains.sh remove myproject.local
```

### Check Domain Status
```bash
./scripts/manage-domains.sh status myproject.local
```

## 📁 Project Structure

```
simple-network-domain/
├── setup-domain.sh          # Main setup wizard
├── scripts/
│   └── manage-domains.sh     # Domain management utilities
├── templates/
│   ├── nginx.conf.template   # nginx configuration template
│   └── dnsmasq.conf.template # dnsmasq configuration template
├── domains/
│   └── active-domains.txt    # List of configured domains
└── docs/
    ├── SETUP.md             # This file
    ├── ROUTER.md            # Router configuration guide
    └── TROUBLESHOOTING.md   # Common issues and solutions
```

## 🚨 Troubleshooting

### Domain doesn't resolve
```bash
# Check dnsmasq is running
sudo systemctl status dnsmasq

# Restart if needed
sudo systemctl restart dnsmasq
```

### "Connection refused" error
```bash
# Check nginx is running
sudo systemctl status nginx

# Check your app is running
curl http://localhost:5173  # your app's port
```

### Works locally but not on other devices
```bash
# Check firewall
sudo ufw status
sudo ufw allow 80
sudo ufw allow 53

# Check services bind to all interfaces
sudo netstat -tlnp | grep :80
sudo netstat -ulnp | grep :53
```

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for comprehensive issue resolution.

## 💡 Tips and Best Practices

### Domain Naming
- Use `.local` or `.dev` extensions
- Keep names short and memorable
- Avoid conflicts with real domains

### Port Management
- Document which ports your projects use
- Use different ports for different projects
- Consider using port ranges (3000-3999, 5000-5999)

### Security Notes
- These domains work only on your local network
- nginx runs on port 80 (standard HTTP)
- No HTTPS by default (add SSL cert if needed)

### Performance
- nginx caches and optimizes requests
- Multiple domains can point to different ports
- No impact on your development workflow

## 🎉 Success!

After setup, you'll have:
- ✅ Professional-looking URLs without ports
- ✅ Network-wide access from any device
- ✅ Easy domain management
- ✅ Zero impact on development workflow

Your development projects now look and feel like real websites! 🚀

## 📚 Next Steps

1. **[Router Setup](ROUTER.md)** - Configure automatic domain resolution
2. **[Troubleshooting](TROUBLESHOOTING.md)** - Fix common issues
3. **Multiple Projects** - Set up domains for all your projects
4. **Share with Team** - Let others use the same domains

Happy developing! 🎯