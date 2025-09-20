# Simple Network Domain Setup

A zero-configuration tool to create custom domains for your local development projects accessible across your home network.

## 🎯 What This Does

# Simple Network Domain

Transform `http://localhost:3000` into `http://myproject.local` and make it accessible from any device on your network!

## 🎯 What This Does

- **Custom Domains**: `myproject.local` instead of `localhost:3000`
- **Network Access**: Works on phones, tablets, other computers
- **No Port Numbers**: Clean URLs without `:3000`, `:5173`, etc.
- **Professional Feel**: Makes development projects look like real websites

## 🚀 Quick Start

```bash
# 1. Clone this repository
git clone <repository-url> simple-network-domain
cd simple-network-domain

# 2. Run the setup wizard
./setup-domain.sh

# 3. Follow the prompts
# Example:
# Domain: myproject.local
# Port: 5173
# Your IP: 192.168.1.234
```

That's it! Now `http://myproject.local` works from any device on your network.

## 📱 Works On Everything

- ✅ **Phones & Tablets** - iOS, Android
- ✅ **Computers** - Windows, Mac, Linux
- ✅ **Same Network** - WiFi or Ethernet
- ✅ **Development Servers** - React, Vue, Next.js, anything on a port

## 🛠️ What It Sets Up

1. **nginx** - Reverse proxy (removes port numbers)
2. **dnsmasq** - DNS server (resolves custom domains)
3. **Firewall** - Opens necessary ports
4. **Domain mapping** - Points your domain to your development server

## 📋 Requirements

- Linux machine (Ubuntu, Debian, Linux Mint, etc.)
- sudo access
- Development project running on a port

## 🔧 Management Commands

```bash
# List all configured domains
./scripts/manage-domains.sh list

# Remove a domain
./scripts/manage-domains.sh remove myproject.local

# Check domain status
./scripts/manage-domains.sh status myproject.local

# Add another domain
./setup-domain.sh

# Health check
./scripts/health-check.sh myproject.local

# Configure network devices
./scripts/configure-devices.sh
```

## 🌐 Network-Wide Setup

For automatic domain resolution on ALL devices (no manual setup needed):

1. **Router Method** (Recommended):
   - Access router admin panel (usually 192.168.1.1)
   - Set Primary DNS to your machine's IP
   - All devices automatically get the DNS settings

2. **Per-Device Method**:
   - Manually configure DNS on each device
   - Set DNS to your machine's IP address

3. **Auto-Configuration Helper**:
   ```bash
   ./scripts/configure-devices.sh
   ```
   Provides QR codes, device instructions, and router setup scripts.

See `docs/ROUTER.md` for detailed instructions.

## 📚 Documentation

- **[Setup Guide](docs/SETUP.md)** - Detailed installation and configuration
- **[Router Configuration](docs/ROUTER.md)** - Network-wide automatic setup
- **[Troubleshooting](docs/TROUBLESHOOTING.md)** - Common issues and solutions

## 🔧 Utility Scripts

- **`setup-domain.sh`** - Interactive domain setup wizard
- **`scripts/manage-domains.sh`** - Domain management (list, remove, status)
- **`scripts/health-check.sh`** - System health and troubleshooting
- **`scripts/configure-devices.sh`** - Network device configuration helper

## 🚨 Troubleshooting

```bash
# Quick health check
./scripts/health-check.sh myproject.local

# Check services
sudo systemctl status nginx dnsmasq

# Test domain resolution
nslookup myproject.local

# Test HTTP access
curl -I http://myproject.local

# Auto-configuration helper
./scripts/configure-devices.sh
```

## 💡 Example Use Cases

- **React Development**: `http://myreactapp.local` instead of `localhost:3000`
- **API Testing**: `http://myapi.local` instead of `localhost:8080`
- **Team Demos**: Show projects on any device without port numbers
- **Client Previews**: Professional URLs for client presentations
- **Multi-Project Development**: Different domains for different projects

## ⚙️ How It Works

1. **nginx** acts as a reverse proxy, forwarding requests from port 80 to your development port
2. **dnsmasq** resolves your custom domain to your machine's IP address
3. **Network configuration** allows other devices to use your machine as a DNS server
4. **Result**: Clean, professional URLs that work network-wide

## 📁 Project Structure

```
simple-network-domain/
├── setup-domain.sh              # Main setup wizard
├── scripts/
│   ├── manage-domains.sh         # Domain management
│   ├── health-check.sh          # System diagnostics
│   └── configure-devices.sh     # Network setup helper
├── templates/
│   ├── nginx.conf.template      # nginx configuration template
│   └── dnsmasq.conf.template    # dnsmasq configuration template
├── domains/
│   └── active-domains.txt       # List of configured domains
└── docs/
    ├── SETUP.md                 # Detailed setup guide
    ├── ROUTER.md                # Router configuration
    └── TROUBLESHOOTING.md       # Issue resolution
```

## 🎉 Success!

After setup:
- ✅ Type `myproject.local` in any browser on your network
- ✅ No more remembering port numbers
- ✅ Professional-looking development URLs
- ✅ Easy device testing and demos
- ✅ Multiple domain support
- ✅ Health monitoring and troubleshooting tools

Perfect for development, testing, and impressing clients! 🚀

## 🛡️ Security Notes

- Domains work only on your local network
- Services bind to your private IP address
- No external internet exposure
- Standard HTTP (add HTTPS if needed)
- Firewall configured for necessary ports only

## 🎯 Pro Tips

- Use `.local` or `.dev` domain extensions
- Keep domain names short and memorable
- Document domain-to-port mappings for your team
- Use health check script for troubleshooting
- Configure router for zero-setup experience

- ✅ No port numbers needed
- ✅ Works on any device on your network  
- ✅ Zero configuration for other devices
- ✅ Professional-looking URLs
- ✅ Perfect for demos and development

## 🚀 Quick Start

1. **Clone or download this project**
2. **Run the setup wizard:**
   ```bash
   ./setup-domain.sh
   ```
3. **Follow the prompts** to configure your custom domain
4. **Start your project** with the generated startup script
5. **Access from any device** using your custom domain

## 📋 Example Usage

```bash
# Setup a custom domain
./setup-domain.sh

# Example interaction:
# Domain name: myproject.local
# Frontend port: 3000
# Backend port: 8080 (optional)

# Generated files:
# - start-myproject.sh (startup script)
# - nginx config for myproject.local
# - DNS configuration

# Start your project
./start-myproject.sh

# Access from any device:
# http://myproject.local
```

## 🛠️ Features

- **Interactive Setup**: Wizard-guided domain configuration
- **Multiple Projects**: Create domains for different projects
- **Frontend + Backend**: Optionally proxy API endpoints
- **Network DNS**: Automatic resolution across your network
- **Firewall Setup**: Automatic port configuration
- **Status Checking**: Health checks and troubleshooting

## 📁 What Gets Created

```
simple-network-domain/
├── setup-domain.sh              # Main setup wizard
├── templates/                   # Configuration templates
│   ├── nginx.conf.template
│   ├── dnsmasq.conf.template
│   └── startup.sh.template
├── domains/                     # Generated domain configs
│   ├── myproject.local/
│   │   ├── nginx.conf
│   │   ├── start-myproject.sh
│   │   └── config.json
│   └── anotherdomain.dev/
│       ├── nginx.conf
│       ├── start-anotherdomain.sh
│       └── config.json
├── scripts/                     # Utility scripts
│   ├── install-dependencies.sh
│   ├── manage-domains.sh
│   └── troubleshoot.sh
└── README.md                    # This file
```

## 🎯 Use Cases

- **Local Development**: Clean URLs for your projects
- **Client Demos**: Professional domains for presentations
- **Team Development**: Shared access across office network
- **Home Labs**: Multiple services with memorable URLs
- **Mobile Testing**: Easy access from phones/tablets

## 🔧 Requirements

- Linux machine (Ubuntu/Debian/Mint)
- sudo access
- Home network with devices on same subnet

## 📖 Documentation

- [Setup Guide](docs/SETUP.md)
- [Router Configuration](docs/ROUTER.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Advanced Configuration](docs/ADVANCED.md)

## 🌟 Examples

Create domains for any project type:
- `myreactapp.local` → React development server
- `myapi.local` → Node.js/Python API server  
- `mydashboard.local` → Admin interface
- `mystatic.local` → Static website
- `mywordpress.local` → WordPress development

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📝 License

MIT License - Use freely for personal and commercial projects.