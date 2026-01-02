#!/bin/bash

# Cloudflare DDNS Update Script
# Updates a DNS A record with the current public IP address

#############################################
# CONFIGURATION
#############################################

# Path to .env configuration file
ENV_FILE="$HOME/.cloudflare/cloudflare-ddns.env"

# Path to file containing Cloudflare API Token (one line, token only)
CF_API_TOKEN_FILE="$HOME/.cloudflare/api_token"

#############################################
# SCRIPT - No need to edit below this line
#############################################

# Function to print messages
log_message() {
    echo "$1"
}

# Function to load .env file
load_env_file() {
    if [ ! -f "$ENV_FILE" ]; then
        log_message "ERROR: .env file not found: $ENV_FILE"
        exit 1
    fi
    
    # Load variables from .env file
    set -a
    source "$ENV_FILE"
    set +a
    
    # Validate required variables
    if [ -z "$CF_ZONE_ID" ]; then
        log_message "ERROR: CF_ZONE_ID not set in .env file"
        exit 1
    fi
    
    if [ -z "$DNS_RECORD" ]; then
        log_message "ERROR: DNS_RECORD not set in .env file"
        exit 1
    fi
    
    # Set defaults for optional variables
    TTL=${TTL:-1}
    PROXIED=${PROXIED:-false}
    REQUIRED_SSID=${REQUIRED_SSID:-""}
}

# Function to get current WiFi SSID
get_current_ssid() {
    local ssid=""
    
    # Try iwgetid first (cleanest output)
    if command -v iwgetid &> /dev/null; then
        ssid=$(iwgetid -r 2>/dev/null)
    fi
    
    # If that fails, try nmcli
    if [ -z "$ssid" ] && command -v nmcli &> /dev/null; then
        ssid=$(nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2)
    fi
    
    echo "$ssid"
}

# Get current public IP address
get_public_ip() {
    # Try multiple services in case one is down
    local ip=""
    
    # Try ipify first
    ip=$(curl -s -4 https://api.ipify.org 2>/dev/null)
    
    # If that fails, try icanhazip
    if [ -z "$ip" ]; then
        ip=$(curl -s -4 https://icanhazip.com 2>/dev/null)
    fi
    
    # If that fails, try ifconfig.me
    if [ -z "$ip" ]; then
        ip=$(curl -s -4 https://ifconfig.me 2>/dev/null)
    fi
    
    echo "$ip"
}

# Validate IP address format
validate_ip() {
    local ip=$1
    if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        return 0
    else
        return 1
    fi
}

# Main script execution
main() {
    log_message "===== Starting Cloudflare DDNS Update ====="
    
    # Load configuration from .env file
    load_env_file
    
    # Read API token from file
    if [ ! -f "$CF_API_TOKEN_FILE" ]; then
        log_message "ERROR: API token file not found: $CF_API_TOKEN_FILE"
        exit 1
    fi
    
    CF_API_TOKEN=$(cat "$CF_API_TOKEN_FILE" | tr -d '[:space:]')
    
    if [ -z "$CF_API_TOKEN" ]; then
        log_message "ERROR: API token file is empty: $CF_API_TOKEN_FILE"
        exit 1
    fi
    
    # Check WiFi SSID if required
    if [ -n "$REQUIRED_SSID" ]; then
        CURRENT_SSID=$(get_current_ssid)
        
        if [ -z "$CURRENT_SSID" ]; then
            log_message "WARNING: Could not determine current WiFi network"
            log_message "Skipping update - not connected to WiFi or unable to detect SSID"
            exit 0
        fi
        
        if [ "$CURRENT_SSID" != "$REQUIRED_SSID" ]; then
            log_message "Not connected to required network '$REQUIRED_SSID' (currently on '$CURRENT_SSID')"
            log_message "Skipping update"
            exit 0
        fi
        
        log_message "Connected to required network: $REQUIRED_SSID"
    fi
    
    # Get current public IP
    CURRENT_IP=$(get_public_ip)
    
    if [ -z "$CURRENT_IP" ]; then
        log_message "ERROR: Failed to retrieve public IP address"
        exit 1
    fi
    
    if ! validate_ip "$CURRENT_IP"; then
        log_message "ERROR: Invalid IP address format: $CURRENT_IP"
        exit 1
    fi
    
    log_message "Current public IP: $CURRENT_IP"
    
    # Get the DNS record ID and current IP from Cloudflare
    CF_RESPONSE=$(curl -s -X GET "https://api.cloudflare.com/client/v4/zones/$CF_ZONE_ID/dns_records?type=A&name=$DNS_RECORD" \
        -H "Authorization: Bearer $CF_API_TOKEN" \
        -H "Content-Type: application/json")
    
    # Check if the API call was successful
    if echo "$CF_RESPONSE" | grep -q '"success":false'; then
        log_message "ERROR: Cloudflare API error"
        log_message "Response: $CF_RESPONSE"
        exit 1
    fi
    
    # Extract record ID and current IP
    RECORD_ID=$(echo "$CF_RESPONSE" | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)
    RECORD_IP=$(echo "$CF_RESPONSE" | grep -o '"content":"[^"]*' | head -1 | cut -d'"' -f4)
    
    if [ -z "$RECORD_ID" ]; then
        log_message "ERROR: DNS record not found. Please check your DNS_RECORD setting."
        log_message "Response: $CF_RESPONSE"
        exit 1
    fi
    
    log_message "DNS record ID: $RECORD_ID"
    log_message "Current DNS IP: $RECORD_IP"
    
    # Check if IP needs updating
    if [ "$CURRENT_IP" = "$RECORD_IP" ]; then
        log_message "IP address unchanged. No update needed."
        exit 0
    fi
    
    log_message "IP address changed! Updating DNS record..."
    
    # Update the DNS record
    UPDATE_RESPONSE=$(curl -s -X PUT "https://api.cloudflare.com/client/v4/zones/$CF_ZONE_ID/dns_records/$RECORD_ID" \
        -H "Authorization: Bearer $CF_API_TOKEN" \
        -H "Content-Type: application/json" \
        --data "{\"type\":\"A\",\"name\":\"$DNS_RECORD\",\"content\":\"$CURRENT_IP\",\"ttl\":$TTL,\"proxied\":$PROXIED}")
    
    # Check if update was successful
    if echo "$UPDATE_RESPONSE" | grep -q '"success":true'; then
        log_message "SUCCESS: DNS record updated from $RECORD_IP to $CURRENT_IP"
    else
        log_message "ERROR: Failed to update DNS record"
        log_message "Response: $UPDATE_RESPONSE"
        exit 1
    fi
    
    log_message "===== Cloudflare DDNS Update Complete ====="
}

# Run the main function
main
