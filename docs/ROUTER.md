# Router Configuration Guide

This guide helps you configure your router so that ALL devices on your network automatically resolve your custom domains without any manual setup.

## 🎯 Goal

After router configuration, any device that connects to your WiFi will automatically be able to access domains like `myproject.local` without any setup.

## 📋 Router Configuration Steps

### Step 1: Access Your Router
1. Open a web browser
2. Navigate to your router's admin interface:
   - Most common: `192.168.1.1` or `192.168.0.1`
   - Netgear: `192.168.1.1` or `routerlogin.net`
   - Linksys: `192.168.1.1` or `myrouter.local`
   - ASUS: `192.168.1.1` or `router.asus.com`
   - TP-Link: `192.168.0.1` or `tplinkwifi.net`
3. Login with admin credentials

### Step 2: Find DNS/DHCP Settings
Look for one of these sections in your router:
- **DHCP Settings**
- **DNS Settings** 
- **LAN Settings**
- **Advanced → LAN → DHCP Server**
- **Internet → DNS**

### Step 3: Configure DNS Server
Set the **Primary DNS Server** to your machine's IP: `192.168.1.234`

**Option A: DHCP DNS Server**
- Find "DHCP Server" settings
- Set "Primary DNS" to: `192.168.1.234`
- Set "Secondary DNS" to: `8.8.8.8` (Google DNS backup)

**Option B: Custom DNS**
- Find "DNS Server" or "Name Server" settings
- Set "Primary DNS" to: `192.168.1.234`
- Set "Secondary DNS" to: `8.8.8.8`

### Step 4: Save and Reboot
1. **Save** the configuration
2. **Reboot** the router
3. **Restart** devices or wait for DHCP lease renewal

## 🔧 Router-Specific Instructions

### Netgear Routers
1. Go to **Advanced → Setup → LAN Setup**
2. Find **Use These DNS Servers**
3. Set Primary DNS: `192.168.1.234`
4. Set Secondary DNS: `8.8.8.8`

### Linksys Routers  
1. Go to **Smart Wi-Fi Tools → Internet**
2. Find **Static DNS 1**: `192.168.1.234`
3. Find **Static DNS 2**: `8.8.8.8`

### ASUS Routers
1. Go to **Advanced Settings → LAN → DHCP Server**
2. Set **DNS Server 1**: `192.168.1.234`
3. Set **DNS Server 2**: `8.8.8.8`

### TP-Link Routers
1. Go to **Advanced → Network → Internet**
2. Set **Primary DNS**: `192.168.1.234`
3. Set **Secondary DNS**: `8.8.8.8`

## 🧪 Testing

After router configuration:

1. **Restart a device** (or wait 12-24 hours for DHCP renewal)
2. **Test DNS resolution:**
   ```bash
   # On Windows
   nslookup myproject.local
   
   # On Mac/Linux  
   dig myproject.local
   ```
3. **Open browser** and navigate to `http://myproject.local`

## 🚨 Troubleshooting

### DNS not working:
- Wait 10-15 minutes after router reboot
- Restart devices to get new DHCP settings
- Check if router has "DNS Relay" or "DNS Proxy" - enable it

### Some devices still don't work:
- Manually set DNS on problematic devices
- Check if devices have static IP configurations
- Some devices cache DNS - restart them

### Router doesn't have DNS settings:
- Look for "Custom DNS" or "Static DNS"
- Try updating router firmware
- Consider router with better DNS support

## 🎯 Alternative: Per-Device Setup

If router configuration isn't available/working:

### Android/iOS:
1. WiFi Settings → Your Network → Modify
2. Advanced Options → Static
3. DNS 1: `192.168.1.234`
4. DNS 2: `8.8.8.8`

### Windows:
1. Network Settings → Change Adapter Options
2. Right-click WiFi → Properties
3. IPv4 → Properties → Use these DNS servers
4. Preferred: `192.168.1.234`, Alternate: `8.8.8.8`

### macOS:
1. System Preferences → Network
2. WiFi → Advanced → DNS
3. Add: `192.168.1.234` and `8.8.8.8`

## 📝 Notes

- **Backup DNS** (8.8.8.8) ensures internet works if your machine is off
- **DHCP lease time** determines how long before devices get new DNS settings
- **Router reboot** is usually required for DNS changes to take effect
- **Some routers** call this "Local DNS" or "Custom DNS"

Once configured, every device on your network will automatically resolve your custom domains! 🎉