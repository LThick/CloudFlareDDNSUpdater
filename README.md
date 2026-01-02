# Cloudflare Dynamic DNS Updater

Automatically update your Cloudflare DNS A record when your dynamic IP address changes. Perfect for home servers, self-hosted services, and remote access setups.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash](https://img.shields.io/badge/bash-4.0%2B-green.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/platform-linux-lightgrey.svg)](https://www.linux.org/)

## Features

- ✅ **Automatic IP Detection** - Fetches your public IP from multiple reliable sources
- ✅ **Smart Updates** - Only updates DNS when your IP actually changes
- ✅ **Network-Aware** - Optional WiFi SSID check to only update when on your home network
- ✅ **Secure** - API tokens stored separately with proper file permissions
- ✅ **Silent Operation** - Runs quietly in the background via cron
- ✅ **Robust** - Fallback mechanisms for IP detection and comprehensive error handling
- ✅ **Easy Setup** - Interactive setup script for quick configuration

## Requirements

### Platform Support

**Linux only** - This solution is designed for Linux systems (Ubuntu, Debian, and other distributions).

- ❌ **Not compatible with macOS** (different networking tools and cron behavior)
- ❌ **Not compatible with Windows** (use WSL if you want to run on Windows)

### System Requirements

- Linux operating system (Ubuntu, Debian, Fedora, Arch, etc.)
- `bash` shell (version 4.0+)
- `curl` command-line tool
- `iwgetid` or `nmcli` (for WiFi network checking, usually pre-installed)
- Active internet connection

### Cloudflare Requirements

- A domain managed by Cloudflare (free plan works fine)
- Cloudflare API token with DNS edit permissions
- An existing DNS A record to update

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/cloudflare-ddns.git
cd cloudflare-ddns
```

### 2. Run the Interactive Setup

```bash
chmod +x setup-cloudflare-ddns.sh
./setup-cloudflare-ddns.sh
```

The setup script will guide you through:
- Creating your API token file
- Configuring your DNS settings
- Setting your WiFi network (optional)

### 3. Test the Script

```bash
./cloudflare-ddns.sh
```

You should see output confirming your IP and DNS status.

### 4. Set Up Automatic Updates

Add to your crontab to run every hour:

```bash
crontab -e
```

Add this line:

```bash
0 * * * * /path/to/cloudflare-ddns.sh > /dev/null 2>&1
```

Done! Your DNS will now update automatically.

## Installation

### Option 1: Quick Install (Recommended)

```bash
# Create scripts directory
mkdir -p ~/scripts

# Download files
cd ~/scripts
wget https://raw.githubusercontent.com/yourusername/cloudflare-ddns/main/cloudflare-ddns.sh
wget https://raw.githubusercontent.com/yourusername/cloudflare-ddns/main/setup-cloudflare-ddns.sh

# Make executable
chmod +x cloudflare-ddns.sh setup-cloudflare-ddns.sh

# Run setup
./setup-cloudflare-ddns.sh
```

### Option 2: Manual Installation

See the [complete setup guide](CLOUDFLARE_DDNS_SETUP.md) for detailed manual installation instructions.

## Configuration

Configuration is stored in two files:

### API Token
Location: `~/.cloudflare/api_token`

Contains your Cloudflare API token (one line, no extra spaces).

### Environment File
Location: `~/.cloudflare/cloudflare-ddns.env`

```bash
# Cloudflare Zone ID (required)
CF_ZONE_ID="your_zone_id_here"

# DNS record to update (required)
DNS_RECORD="home.example.com"

# Required WiFi SSID - only update when on this network (optional)
REQUIRED_SSID="YourHomeWiFi"

# TTL in seconds - 1 for auto (optional)
TTL=1

# Proxy through Cloudflare - true for orange cloud, false for grey (optional)
PROXIED=false
```

## Getting Cloudflare Credentials

### Create an API Token

1. Log in to [Cloudflare Dashboard](https://dash.cloudflare.com)
2. Go to **My Profile** → **API Tokens**
3. Click **Create Token**
4. Use the **Edit zone DNS** template
5. Set permissions: **Zone → DNS → Edit**
6. Set zone resources: **Include → Specific zone → [Your Domain]**
7. Create and copy the token

### Find Your Zone ID

1. Go to your domain in Cloudflare Dashboard
2. On the **Overview** page, scroll to the right sidebar
3. Find **Zone ID** under the **API** section
4. Copy the value

See the [setup guide](CLOUDFLARE_DDNS_SETUP.md) for detailed instructions with screenshots.

## Usage

### Run Manually

```bash
./cloudflare-ddns.sh
```

### Check Your Current WiFi Network

```bash
iwgetid -r
```

### Check Your Public IP

```bash
curl https://api.ipify.org
```

### View Cron Jobs

```bash
crontab -l
```

### Test Without Updating

The script automatically skips updates if:
- You're not on the required WiFi network (if configured)
- Your IP hasn't changed since the last update

## Automation

### Recommended Cron Schedules

**Every hour (recommended):**
```bash
0 * * * * /path/to/cloudflare-ddns.sh > /dev/null 2>&1
```

**Every 30 minutes:**
```bash
*/30 * * * * /path/to/cloudflare-ddns.sh > /dev/null 2>&1
```

**Every 15 minutes:**
```bash
*/15 * * * * /path/to/cloudflare-ddns.sh > /dev/null 2>&1
```

**Every 2 hours:**
```bash
0 */2 * * * /path/to/cloudflare-ddns.sh > /dev/null 2>&1
```

## How It Works

1. **WiFi Check** (optional) - Verifies you're on the correct network
2. **IP Detection** - Fetches your current public IP from multiple sources:
   - api.ipify.org
   - icanhazip.com
   - ifconfig.me
3. **DNS Query** - Retrieves the current DNS record from Cloudflare
4. **Comparison** - Compares your current IP with the DNS record
5. **Update** - Updates Cloudflare only if the IP has changed
6. **Silent Exit** - Completes with no output (perfect for cron)

## Troubleshooting

### Common Issues

**"API token file not found"**
```bash
# Verify file exists
ls -la ~/.cloudflare/api_token

# Recreate if needed
./setup-cloudflare-ddns.sh
```

**"DNS record not found"**
- Ensure the DNS A record exists in Cloudflare
- Verify the DNS_RECORD value matches exactly (case-sensitive)
- Check for typos in the domain name

**"Not connected to required network"**
- This is normal when away from home
- Check your current network: `iwgetid -r`
- To disable this check, set `REQUIRED_SSID=""` in the .env file

**Script not running via cron**
```bash
# Test with logging
0 * * * * /path/to/cloudflare-ddns.sh >> /tmp/ddns-test.log 2>&1

# Wait an hour and check
cat /tmp/ddns-test.log
```

See the [complete troubleshooting guide](CLOUDFLARE_DDNS_SETUP.md#troubleshooting) for more solutions.

## Advanced Configuration

### Disable WiFi Network Check

Edit `~/.cloudflare/cloudflare-ddns.env`:

```bash
REQUIRED_SSID=""
```

### Enable Cloudflare Proxy (Orange Cloud)

Edit `~/.cloudflare/cloudflare-ddns.env`:

```bash
PROXIED=true
```

### Update Multiple DNS Records

Create separate configuration files for each record:

```bash
cp ~/.cloudflare/cloudflare-ddns.env ~/.cloudflare/cloudflare-ddns-vpn.env
# Edit the new file with different DNS_RECORD value
```

Then create multiple cron entries pointing to different config files.

See the [advanced configuration guide](CLOUDFLARE_DDNS_SETUP.md#advanced-configuration) for more options.

## Security

### File Permissions

The setup script automatically sets secure permissions:

```bash
~/.cloudflare/              # 700 (drwx------)
~/.cloudflare/api_token     # 600 (-rw-------)
~/.cloudflare/*.env         # 600 (-rw-------)
```

### Best Practices

- ✅ Never commit credentials to version control
- ✅ Use API tokens with minimal required permissions
- ✅ Rotate tokens periodically
- ✅ Store tokens separately from scripts
- ✅ Use `.gitignore` to exclude credential files

### .gitignore Example

```
.cloudflare/
*.env
api_token
```

## Documentation

- [Complete Setup Guide](CLOUDFLARE_DDNS_SETUP.md) - Detailed installation and configuration
- [Cloudflare API Docs](https://developers.cloudflare.com/api/) - Official API documentation
- [Crontab Guide](https://crontab.guru/) - Cron schedule expressions

## Use Cases

- 🏠 **Home Server Access** - Keep your home server accessible via domain name
- 🎮 **Game Servers** - Host game servers with a stable domain
- 📹 **Security Cameras** - Remote access to home security systems
- 💾 **NAS/File Servers** - Access your files from anywhere
- 🔧 **Self-Hosted Services** - Run any service that needs external access
- 🌐 **VPN Endpoints** - Keep VPN endpoints accessible

## Why This Solution?

### Advantages Over Alternatives

- **Free** - No subscription fees, works with Cloudflare's free plan
- **Lightweight** - Single bash script, no heavy dependencies
- **Reliable** - Multiple fallbacks for IP detection
- **Flexible** - Network-aware, configurable update frequency
- **Secure** - Token-based authentication, proper file permissions
- **Silent** - Perfect for cron, no unnecessary notifications

### Comparison to Other Methods

| Feature | This Solution | Cloudflare DDNS Clients | Router DDNS |
|---------|---------------|-------------------------|-------------|
| **Free** | ✅ | ✅ | ❌ (varies) |
| **No Dependencies** | ✅ | ❌ | ✅ |
| **Network-Aware** | ✅ | ❌ | ❌ |
| **Multiple Records** | ✅ | ✅ | ❌ |
| **Custom Schedule** | ✅ | ❌ | ❌ |
| **Linux Native** | ✅ | ✅ | ❌ |

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Reporting Issues

Found a bug? Have a suggestion? Please open an issue on GitHub with:
- Your Linux distribution and version
- Steps to reproduce the problem
- Expected vs actual behavior
- Relevant error messages

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Thanks to Cloudflare for their excellent API and free DNS service
- Thanks to ipify.org, icanhazip.com, and ifconfig.me for providing free IP lookup services

## Support

- 📖 [Documentation](CLOUDFLARE_DDNS_SETUP.md)
- 🐛 [Issue Tracker](https://github.com/yourusername/cloudflare-ddns/issues)
- 💬 [Discussions](https://github.com/yourusername/cloudflare-ddns/discussions)

## Changelog

### Version 1.0.0 (2025-01-02)

- Initial release
- Automatic IP detection with multiple fallbacks
- WiFi network checking
- Secure token storage
- Configuration via .env file
- Interactive setup script
- Comprehensive error handling
- Cron-compatible silent operation

---

**⭐ If you find this useful, please star the repository!**

Made with ❤️ for the self-hosting community
