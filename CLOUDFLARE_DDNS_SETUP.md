# Cloudflare Dynamic DNS Setup Guide

Complete guide for setting up automatic DNS updates for dynamic IP addresses using Cloudflare.

## Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Testing](#testing)
- [Automation with Cron](#automation-with-cron)
- [Troubleshooting](#troubleshooting)
- [Advanced Configuration](#advanced-configuration)
- [Security Considerations](#security-considerations)

---

## Overview

This solution automatically updates your Cloudflare DNS A record whenever your public IP address changes. The script:

- Checks your current public IP address
- Only updates DNS when connected to your home WiFi network (optional)
- Compares with the existing DNS record
- Updates Cloudflare only if the IP has changed
- Runs silently in the background via cron

### How It Works

1. Script runs hourly via cron
2. Verifies you're on the correct WiFi network (if configured)
3. Fetches your current public IP from multiple sources
4. Queries Cloudflare for the current DNS record
5. Updates DNS only if IP has changed
6. Exits silently with no output

---

## Prerequisites

### System Requirements

- Ubuntu Linux (or any Debian-based system)
- `curl` installed
- `bash` shell
- WiFi connection (for SSID checking)

### Cloudflare Requirements

- A domain managed by Cloudflare (free plan is fine)
- An existing DNS A record for the domain/subdomain you want to update
- Cloudflare API token with appropriate permissions

---

## Installation

### Step 1: Download the Files

You should have the following files:

```
cloudflare-ddns.sh              # Main script
setup-cloudflare-ddns.sh        # Interactive setup helper
cloudflare-ddns.env.example     # Example configuration file
```

### Step 2: Move Files to a Permanent Location

```bash
# Create a directory for the script
mkdir -p ~/scripts

# Move the main script
mv cloudflare-ddns.sh ~/scripts/
chmod +x ~/scripts/cloudflare-ddns.sh

# Move the setup script
mv setup-cloudflare-ddns.sh ~/scripts/
chmod +x ~/scripts/setup-cloudflare-ddns.sh
```

---

## Configuration

You have two options for configuration: **Interactive Setup** (recommended) or **Manual Setup**.

### Option A: Interactive Setup (Recommended)

Run the setup script which will guide you through the process:

```bash
cd ~/scripts
./setup-cloudflare-ddns.sh
```

The script will prompt you for:

1. **Cloudflare API Token** - Your API token (see below for how to create)
2. **Zone ID** - Your Cloudflare zone ID (see below for how to find)
3. **DNS Record** - The domain/subdomain to update (e.g., `home.example.com`)
4. **WiFi SSID** - Your home WiFi network name (e.g., `RosiePark`)
5. **TTL** - Time to live (press Enter for default: 1 = auto)
6. **Proxied** - Whether to proxy through Cloudflare (press Enter for default: false)

The script will create:
- `~/.cloudflare/api_token` - Your API token (600 permissions)
- `~/.cloudflare/cloudflare-ddns.env` - Your configuration (600 permissions)

### Option B: Manual Setup

#### 1. Create Configuration Directory

```bash
mkdir -p ~/.cloudflare
chmod 700 ~/.cloudflare
```

#### 2. Create API Token File

```bash
echo "your_actual_api_token_here" > ~/.cloudflare/api_token
chmod 600 ~/.cloudflare/api_token
```

#### 3. Create Configuration File

```bash
nano ~/.cloudflare/cloudflare-ddns.env
```

Add the following content:

```bash
# Cloudflare Zone ID
CF_ZONE_ID="your_zone_id_here"

# DNS record to update
DNS_RECORD="home.example.com"

# Required WiFi SSID (leave empty to disable)
REQUIRED_SSID="RosiePark"

# TTL in seconds (1 = auto)
TTL=1

# Proxy status (true = orange cloud, false = grey cloud)
PROXIED=false
```

Save and set permissions:

```bash
chmod 600 ~/.cloudflare/cloudflare-ddns.env
```

---

## Getting Cloudflare Credentials

### Creating a Cloudflare API Token

1. Log in to your [Cloudflare Dashboard](https://dash.cloudflare.com)
2. Click on your profile icon (top right) → **My Profile**
3. Select **API Tokens** from the left menu
4. Click **Create Token**
5. Use the **Edit zone DNS** template
6. Configure the token:
   - **Permissions**: Zone → DNS → Edit
   - **Zone Resources**: Include → Specific zone → [Select your domain]
7. Click **Continue to summary**
8. Click **Create Token**
9. **Copy the token immediately** - you won't be able to see it again!

### Finding Your Zone ID

1. In the [Cloudflare Dashboard](https://dash.cloudflare.com), select your domain
2. On the **Overview** page, scroll down
3. Look in the **right sidebar** under the **API** section
4. Find **Zone ID** - it's a string like `a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6`
5. Click the copy icon

### Creating Your DNS Record

Before running the script, ensure the DNS record exists:

1. Go to your domain in Cloudflare
2. Click **DNS** → **Records**
3. If the record doesn't exist, add it:
   - **Type**: A
   - **Name**: Your subdomain (e.g., `home`) or `@` for root domain
   - **IPv4 address**: Any IP for now (script will update it)
   - **Proxy status**: Match what you set in configuration
   - **TTL**: Auto

---

## Testing

### Test the Script Manually

Before setting up automation, test the script:

```bash
cd ~/scripts
./cloudflare-ddns.sh
```

**Expected Output (first run):**

```
===== Starting Cloudflare DDNS Update =====
Connected to required network: RosiePark
Current public IP: 81.xxx.xxx.xxx
DNS record ID: abc123def456...
Current DNS IP: 192.0.2.1
IP address changed! Updating DNS record...
SUCCESS: DNS record updated from 192.0.2.1 to 81.xxx.xxx.xxx
===== Cloudflare DDNS Update Complete =====
```

**Expected Output (subsequent runs with no change):**

```
===== Starting Cloudflare DDNS Update =====
Connected to required network: RosiePark
Current public IP: 81.xxx.xxx.xxx
DNS record ID: abc123def456...
Current DNS IP: 81.xxx.xxx.xxx
IP address unchanged. No update needed.
===== Cloudflare DDNS Update Complete =====
```

**If you're on a different WiFi network:**

```
===== Starting Cloudflare DDNS Update =====
Not connected to required network 'RosiePark' (currently on 'CoffeeShop-WiFi')
Skipping update
```

### Verify in Cloudflare

1. Go to your Cloudflare dashboard
2. Navigate to **DNS** → **Records**
3. Find your A record
4. Verify the IP address matches your current public IP

You can check your public IP with:

```bash
curl https://api.ipify.org
```

---

## Automation with Cron

Once testing is successful, set up automatic updates.

### Add Cron Job

The script automatically detects your home directory, making it compatible with cron's minimal environment.

1. Open your crontab:

```bash
crontab -e
```

2. Add the following line (adjust path if needed):

```bash
# Run Cloudflare DDNS update every hour (silent)
0 * * * * /home/yourusername/scripts/cloudflare-ddns.sh > /dev/null 2>&1
```

Replace `/home/yourusername` with your actual home directory path, or use `$HOME`:

```bash
0 * * * * $HOME/scripts/cloudflare-ddns.sh > /dev/null 2>&1
```

3. Save and exit (in nano: Ctrl+X, then Y, then Enter)

### Alternative Schedules

**Every 30 minutes:**
```bash
*/30 * * * * $HOME/scripts/cloudflare-ddns.sh > /dev/null 2>&1
```

**Every 15 minutes:**
```bash
*/15 * * * * $HOME/scripts/cloudflare-ddns.sh > /dev/null 2>&1
```

**Every 2 hours:**
```bash
0 */2 * * * $HOME/scripts/cloudflare-ddns.sh > /dev/null 2>&1
```

### Verify Cron is Running

Check that cron service is active:

```bash
systemctl status cron
```

View your cron jobs:

```bash
crontab -l
```

---

## Troubleshooting

### Common Issues

#### "API token file not found"

**Problem:** The script can't find `~/.cloudflare/api_token`

**Solution:**
```bash
# Verify file exists
ls -la ~/.cloudflare/api_token

# If not, create it
echo "your_api_token" > ~/.cloudflare/api_token
chmod 600 ~/.cloudflare/api_token
```

#### "CF_ZONE_ID not set in .env file"

**Problem:** The configuration file is missing or incomplete

**Solution:**
```bash
# Verify file exists
cat ~/.cloudflare/cloudflare-ddns.env

# If missing, run setup again
cd ~/scripts
./setup-cloudflare-ddns.sh
```

#### "DNS record not found"

**Problem:** The DNS record doesn't exist in Cloudflare, or the name doesn't match

**Solution:**
1. Check Cloudflare dashboard for the exact record name
2. Verify `DNS_RECORD` in your `.env` file matches exactly
3. For subdomain `home.example.com`, use exactly that (not just `home`)
4. For root domain, use `example.com` or `@`

#### "Failed to retrieve public IP address"

**Problem:** Network connectivity issue or IP lookup services are down

**Solution:**
- Check internet connection: `ping -c 4 8.8.8.8`
- Test IP lookup manually: `curl https://api.ipify.org`
- Wait and try again (script tries 3 different services)

#### "Cloudflare API error"

**Problem:** Invalid API token or insufficient permissions

**Solution:**
1. Verify token is correct (no extra spaces/newlines)
2. Check token hasn't expired in Cloudflare dashboard
3. Verify token has **Zone → DNS → Edit** permission
4. Ensure token is for the correct zone

#### "Not connected to required network"

**Problem:** You're not on the specified WiFi network

**Solution:**
- This is expected behavior when away from home
- Check current network: `iwgetid -r`
- If at home, verify SSID spelling matches exactly (case-sensitive)
- To disable this check, set `REQUIRED_SSID=""` in `.env` file

#### Cron Job Not Running

**Problem:** Script doesn't seem to run automatically

**Solution:**
```bash
# Check cron is running
systemctl status cron

# View cron logs (location varies by distribution)
grep CRON /var/log/syslog

# Test with output to file
0 * * * * $HOME/scripts/cloudflare-ddns.sh >> /tmp/ddns-test.log 2>&1

# Check the log after an hour
cat /tmp/ddns-test.log
```

#### "HOME directory not found" in Cron

**Problem:** Script can't locate configuration files when run via cron

**Solution:**
The script automatically detects your home directory. If you still have issues:

1. Verify the script is in the correct location:
   ```bash
   ls -l ~/scripts/cloudflare-ddns.sh
   ```

2. Use absolute path in crontab:
   ```bash
   0 * * * * /home/yourusername/scripts/cloudflare-ddns.sh > /dev/null 2>&1
   ```

3. Check configuration files exist:
   ```bash
   ls -la ~/.cloudflare/
   ```

### Debug Mode

To see what's happening, run the script manually:

```bash
cd ~/scripts
bash -x ./cloudflare-ddns.sh
```

This shows each command as it executes.

---

## Advanced Configuration

### Cron Environment Notes

The script is designed to work in cron's minimal environment. When you add a job using `crontab -e`:

- Jobs run as your user (same UID/GID)
- The script automatically detects your home directory even if `$HOME` isn't set
- File permissions are checked as your user
- No need to specify full paths in crontab - the script handles it internally

**User crontab vs System crontab:**
- `crontab -e` (user crontab): Runs as your user - **use this method**
- `/etc/crontab` (system crontab): Can run as any user - not recommended for this script

### Multiple DNS Records

To update multiple DNS records, create separate configuration files:

1. Create additional `.env` files:

```bash
cp ~/.cloudflare/cloudflare-ddns.env ~/.cloudflare/cloudflare-ddns-vpn.env
nano ~/.cloudflare/cloudflare-ddns-vpn.env
# Update DNS_RECORD to vpn.example.com
```

2. Modify the script or create copies:

```bash
cp ~/scripts/cloudflare-ddns.sh ~/scripts/cloudflare-ddns-vpn.sh
# Edit to use different ENV_FILE path
```

3. Add multiple cron entries:

```bash
0 * * * * $HOME/scripts/cloudflare-ddns.sh > /dev/null 2>&1
0 * * * * $HOME/scripts/cloudflare-ddns-vpn.sh > /dev/null 2>&1
```

### Disable WiFi Network Check

To update DNS regardless of which network you're on:

Edit `~/.cloudflare/cloudflare-ddns.env`:

```bash
# Leave empty to disable
REQUIRED_SSID=""
```

### Enable Cloudflare Proxy (Orange Cloud)

To proxy traffic through Cloudflare:

Edit `~/.cloudflare/cloudflare-ddns.env`:

```bash
PROXIED=true
```

**Note:** When proxied, Cloudflare hides your actual IP and provides DDoS protection.

### Custom TTL

To set a manual TTL (useful for faster propagation):

Edit `~/.cloudflare/cloudflare-ddns.env`:

```bash
TTL=300  # 5 minutes
```

Valid values: 1 (auto), or 120-7200 seconds

---

## Security Considerations

### File Permissions

The setup script automatically sets secure permissions:

```bash
~/.cloudflare/           # 700 (drwx------)
~/.cloudflare/api_token  # 600 (-rw-------)
~/.cloudflare/*.env      # 600 (-rw-------)
```

To verify:

```bash
ls -la ~/.cloudflare/
```

### API Token Security

- **Never commit** your API token to version control
- Use tokens with **minimal permissions** (only DNS Edit for specific zone)
- **Rotate tokens** periodically (create new, update file, delete old)
- Store tokens separately from the script

### Version Control

If storing the script in Git:

Create `.gitignore`:

```bash
# Cloudflare credentials
.cloudflare/
*.env
api_token
```

Only commit:
- `cloudflare-ddns.sh`
- `setup-cloudflare-ddns.sh`
- `cloudflare-ddns.env.example`

## Maintenance

### Updating Configuration

To change settings:

```bash
nano ~/.cloudflare/cloudflare-ddns.env
```

No need to restart anything - changes take effect on next run.

### Checking Current IP

View your current public IP:

```bash
curl https://api.ipify.org
```

View your current DNS record:

```bash
dig home.example.com +short
```

### Rotating API Token

1. Create new token in Cloudflare dashboard
2. Update token file:
   ```bash
   echo "new_token_here" > ~/.cloudflare/api_token
   ```
3. Delete old token in Cloudflare dashboard

### Viewing Cron Logs

Check when the script last ran (varies by distribution):

**Ubuntu/Debian:**
```bash
grep cloudflare-ddns /var/log/syslog
```

**Other systems:**
```bash
journalctl -u cron | grep cloudflare-ddns
```

---

## Uninstallation

To completely remove the setup:

```bash
# Remove cron job
crontab -e
# Delete the line with cloudflare-ddns.sh

# Remove files
rm -rf ~/.cloudflare
rm ~/scripts/cloudflare-ddns.sh
rm ~/scripts/setup-cloudflare-ddns.sh

# Remove DNS record from Cloudflare (optional)
# Do this manually in Cloudflare dashboard
```

---

## Quick Reference

### File Locations

```
~/scripts/cloudflare-ddns.sh              # Main script
~/scripts/setup-cloudflare-ddns.sh        # Setup helper
~/.cloudflare/api_token                   # API token
~/.cloudflare/cloudflare-ddns.env         # Configuration
```

### Common Commands

```bash
# Run script manually
~/scripts/cloudflare-ddns.sh

# Edit configuration
nano ~/.cloudflare/cloudflare-ddns.env

# View cron jobs
crontab -l

# Edit cron jobs
crontab -e

# Check current public IP
curl https://api.ipify.org

# Check current WiFi network
iwgetid -r

# Check DNS record
dig home.example.com +short
```

---

## Support and Resources

### Cloudflare Resources

- [Cloudflare Dashboard](https://dash.cloudflare.com)
- [API Documentation](https://developers.cloudflare.com/api/)
- [DNS Documentation](https://developers.cloudflare.com/dns/)

### Testing Services

- IP Check: https://api.ipify.org
- Alternative: https://icanhazip.com
- Alternative: https://ifconfig.me

### Cron Expression Helper

- [Crontab Guru](https://crontab.guru/) - Explain cron expressions

---

## Changelog

### Version 1.0
- Initial release
- WiFi network checking
- Multiple IP lookup services
- Silent operation for cron
- Secure token storage
- Configuration via .env file

---

## License

This script is provided as-is for personal use. Modify as needed for your requirements.

---

**Setup Complete!** Your Cloudflare DDNS updater should now be running automatically.
