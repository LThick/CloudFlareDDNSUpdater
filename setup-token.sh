#!/bin/bash

# Setup script for Cloudflare DDNS configuration

TOKEN_DIR="$HOME/.cloudflare"
TOKEN_FILE="$TOKEN_DIR/api_token"
ENV_FILE="$TOKEN_DIR/.env"

echo "=========================================="
echo "Cloudflare DDNS Configuration Setup"
echo "=========================================="
echo

# Create directory if it doesn't exist
if [ ! -d "$TOKEN_DIR" ]; then
    echo "Creating directory: $TOKEN_DIR"
    mkdir -p "$TOKEN_DIR"
    chmod 700 "$TOKEN_DIR"
fi

# ============================================
# Step 1: API Token
# ============================================
echo "Step 1: API Token Setup"
echo "----------------------"

if [ -f "$TOKEN_FILE" ]; then
    echo "Token file already exists at: $TOKEN_FILE"
    read -p "Do you want to update it? (yes/no): " UPDATE_TOKEN
    echo
else
    UPDATE_TOKEN="yes"
fi

if [ "$UPDATE_TOKEN" = "yes" ]; then
    echo "Please paste your Cloudflare API token below:"
    echo "(It will not be displayed as you type)"
    read -s API_TOKEN
    echo
    
    if [ -z "$API_TOKEN" ]; then
        echo "ERROR: No token provided. Aborting."
        exit 1
    fi
    
    echo "$API_TOKEN" > "$TOKEN_FILE"
    chmod 600 "$TOKEN_FILE"
    echo "✓ API token saved to: $TOKEN_FILE"
else
    echo "✓ Keeping existing token"
fi

echo

# ============================================
# Step 2: Environment Configuration
# ============================================
echo "Step 2: Configuration (.env file)"
echo "----------------------------------"

if [ -f "$ENV_FILE" ]; then
    echo "Configuration file already exists at: $ENV_FILE"
    read -p "Do you want to update it? (yes/no): " UPDATE_ENV
    echo
else
    UPDATE_ENV="yes"
fi

if [ "$UPDATE_ENV" = "yes" ]; then
    # Prompt for Zone ID
    echo "Enter your Cloudflare Zone ID:"
    echo "(Find this in your Cloudflare dashboard > Overview > API section)"
    read -p "Zone ID: " ZONE_ID
    
    if [ -z "$ZONE_ID" ]; then
        echo "ERROR: Zone ID is required. Aborting."
        exit 1
    fi
    
    # Prompt for DNS Record
    echo
    echo "Enter the DNS record to update:"
    echo "(e.g., home.yourdomain.com or yourdomain.com for root)"
    read -p "DNS Record: " DNS_REC
    
    if [ -z "$DNS_REC" ]; then
        echo "ERROR: DNS record is required. Aborting."
        exit 1
    fi
    
    # Prompt for WiFi SSID
    echo
    echo "Enter the required WiFi SSID (leave empty to disable check):"
    echo "(DNS will only update when connected to this network)"
    read -p "WiFi SSID: " WIFI_SSID
    
    # Create .env file
    cat > "$ENV_FILE" << EOF
# Cloudflare DDNS Configuration
# Generated: $(date)

# Cloudflare Zone ID
CF_ZONE_ID="$ZONE_ID"

# DNS record to update
DNS_RECORD="$DNS_REC"

EOF
    
    # Add SSID if provided
    if [ -n "$WIFI_SSID" ]; then
        echo "# Required WiFi SSID - only update DNS when connected to this network" >> "$ENV_FILE"
        echo "REQUIRED_SSID=\"$WIFI_SSID\"" >> "$ENV_FILE"
    else
        echo "# Required WiFi SSID - disabled (will update from any network)" >> "$ENV_FILE"
        echo "# REQUIRED_SSID=\"\"" >> "$ENV_FILE"
    fi
    
    # Add optional settings
    cat >> "$ENV_FILE" << EOF

# Optional: TTL in seconds (1 = auto, 120-7200 for manual)
TTL=1

# Optional: Proxy status (true = Cloudflare proxy, false = DNS only)
PROXIED=false
EOF
    
    chmod 600 "$ENV_FILE"
    echo
    echo "✓ Configuration saved to: $ENV_FILE"
else
    echo "✓ Keeping existing configuration"
fi

echo
echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo
echo "Files created:"
echo "  - API Token: $TOKEN_FILE (permissions: 600)"
echo "  - Config:    $ENV_FILE (permissions: 600)"
echo
echo "You can now run: cloudflare-ddns.sh"
echo
echo "To edit configuration later:"
echo "  nano $ENV_FILE"
echo
