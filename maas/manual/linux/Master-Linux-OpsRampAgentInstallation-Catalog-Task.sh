#!/bin/bash
# SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP
set -euo pipefail

echo "========== OpsRamp Agent Installation Started =========="

API_KEY="<%=cypher.read('secret/access-key')%>"
SECRET_KEY="<%=cypher.read('secret/secret-key')%>"
SERVER_URL="<%=cypher.read('secret/url')%>"
INTEGRATION_ID="<%=cypher.read('secret/Integration-id')%>"
LOG_VERIFY="false"

DEB_URL="<%=cypher.read('secret/opsramp/linux/agent-download-url')%>"
DEB_FILE="/tmp/opsramp-agent_20.0.0-1_amd64.deb"

MAX_WAIT=120
WAIT_INTERVAL=10
WAITED=0

# ----------------------------------------------------
# Validate required values
# ----------------------------------------------------
if [[ -z "${API_KEY}" || -z "${SECRET_KEY}" || -z "${SERVER_URL}" || -z "${INTEGRATION_ID}" ]]; then
  echo "ERROR: Missing required configuration values."
  exit 1
fi

# ----------------------------------------------------
# Auto-detect proxy — inline (CRLF safe, no function)
# ----------------------------------------------------
RAW_PROXY=""

# 1. Check shell environment variables
for var in https_proxy http_proxy HTTPS_PROXY HTTP_PROXY; do
    val="${!var:-}"
    if [[ -n "$val" ]]; then
        RAW_PROXY="$val"
        echo "Proxy detected from env ($var): $RAW_PROXY"
        break
    fi
done

# 2. Check /etc/environment
if [[ -z "$RAW_PROXY" && -f /etc/environment ]]; then
    for var in https_proxy http_proxy HTTPS_PROXY HTTP_PROXY; do
        val=$(grep -i "^${var}=" /etc/environment 2>/dev/null | cut -d'=' -f2- | tr -d '"' | head -1 || true)
        if [[ -n "$val" ]]; then
            RAW_PROXY="$val"
            echo "Proxy detected from /etc/environment: $RAW_PROXY"
            break
        fi
    done
fi

# 3. Check /etc/profile.d/*.sh
if [[ -z "$RAW_PROXY" ]]; then
    for f in /etc/profile.d/*.sh; do
        [[ -f "$f" ]] || continue
        for var in https_proxy http_proxy HTTPS_PROXY HTTP_PROXY; do
            val=$(grep -i "export ${var}=" "$f" 2>/dev/null | cut -d'=' -f2- | tr -d '"' | head -1 || true)
            if [[ -n "$val" ]]; then
                RAW_PROXY="$val"
                echo "Proxy detected from $f: $RAW_PROXY"
                break 2
            fi
        done
    done
fi

# ----------------------------------------------------
# Parse proxy URL
# ----------------------------------------------------
PROXY_HOST=""
PROXY_PORT=""
PROXY_TYPE=""

if [[ -n "$RAW_PROXY" ]]; then
    PROXY_TYPE=$(echo "$RAW_PROXY" | grep -oP '^[a-z]+(?=://)' || echo "http")
    STRIPPED=$(echo "$RAW_PROXY" | sed 's|^[a-z]*://||' | sed 's|.*@||')
    PROXY_HOST=$(echo "$STRIPPED" | cut -d':' -f1)
    PROXY_PORT=$(echo "$STRIPPED" | cut -d':' -f2 | tr -d '/')

    if [[ -z "$PROXY_HOST" || -z "$PROXY_PORT" ]]; then
        echo "WARNING: Could not parse proxy host/port. Falling back to proxyless."
        PROXY_HOST=""
        PROXY_PORT=""
        PROXY_TYPE=""
    else
        echo "Proxy parsed → Type: $PROXY_TYPE | Host: $PROXY_HOST | Port: $PROXY_PORT"
    fi
else
    echo "No proxy detected. Proceeding with proxyless configuration."
fi

# ----------------------------------------------------
# Clear apt proxy (prevents apt-get failures)
# ----------------------------------------------------
echo 'Acquire::http::Proxy "false";' > /etc/apt/apt.conf.d/99no-proxy
echo 'Acquire::https::Proxy "false";' >> /etc/apt/apt.conf.d/99no-proxy

# ----------------------------------------------------
# Wait for dpkg / apt locks
# ----------------------------------------------------
echo "Checking for dpkg/apt locks..."
while lsof /var/lib/dpkg/lock >/dev/null 2>&1 || \
      lsof /var/lib/dpkg/lock-frontend >/dev/null 2>&1 || \
      lsof /var/lib/apt/lists/lock >/dev/null 2>&1 || \
      lsof /var/cache/apt/archives/lock >/dev/null 2>&1; do
    if [ "$WAITED" -ge "$MAX_WAIT" ]; then
        echo "ERROR: Timed out waiting for dpkg lock."
        exit 1
    fi
    echo "Package manager locked... waiting ${WAIT_INTERVAL}s..."
    sleep "$WAIT_INTERVAL"
    WAITED=$((WAITED + WAIT_INTERVAL))
done
echo "Package manager lock cleared."

# ----------------------------------------------------
# Install if not already installed
# ----------------------------------------------------
if dpkg -l | grep -q "^ii  opsramp-agent"; then
    echo "OpsRamp Agent already installed. Skipping package install."
else
    echo "OpsRamp Agent not found. Installing..."
    echo "Downloading OpsRamp Agent..."

    if [[ -n "$PROXY_HOST" ]]; then
        curl -fSL --retry 3 --retry-delay 5 -k \
            --proxy "${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}" \
            -o "$DEB_FILE" "$DEB_URL"
    else
        curl -fSL --retry 3 --retry-delay 5 -k -o "$DEB_FILE" "$DEB_URL"
    fi

    echo "Installing OpsRamp Agent..."
    dpkg -i "$DEB_FILE" || true

    echo "Fixing missing dependencies (if any)..."
    apt-get update -y
    apt-get install -f -y

    echo "Installation completed."
    rm -f "$DEB_FILE"
fi

# ----------------------------------------------------
# Configure Agent — Proxy or Proxyless
# ----------------------------------------------------
if [ -x /opt/opsramp/agent/bin/configure ]; then
    if [[ -n "$PROXY_HOST" ]]; then
        echo "Configuring OpsRamp Agent with Proxy..."
        /opt/opsramp/agent/bin/configure \
          -K "$API_KEY" \
          -S "$SECRET_KEY" \
          -s "$SERVER_URL" \
          -F "$INTEGRATION_ID" \
          -L "$LOG_VERIFY" \
          -m proxy \
          -x "$PROXY_HOST" \
          -p "$PROXY_PORT" \
          -t "$PROXY_TYPE"
    else
        echo "Configuring OpsRamp Agent without Proxy..."
        /opt/opsramp/agent/bin/configure \
          -K "$API_KEY" \
          -S "$SECRET_KEY" \
          -s "$SERVER_URL" \
          -F "$INTEGRATION_ID" \
          -L "$LOG_VERIFY"
    fi
else
    echo "ERROR: Configure binary not found!"
    exit 1
fi

echo "========== Installation Completed Successfully =========="