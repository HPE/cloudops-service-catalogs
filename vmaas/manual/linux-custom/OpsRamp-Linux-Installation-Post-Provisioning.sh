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

MAX_WAIT=120   # 10 minutes max wait for dpkg locks
WAIT_INTERVAL=10
WAITED=0

# ----------------------------------------------------
# Validate required values
# ----------------------------------------------------
if [[ -z "${API_KEY}" || -z "${SECRET_KEY}" || -z "${SERVER_URL}" || -z "${INTEGRATION_ID}" || -z "${DEB_URL}" ]]; then
  echo "ERROR: Missing required configuration values."
  exit 1
fi

# ----------------------------------------------------
# Wait for dpkg / apt locks (Provisioning safe)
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
    curl -fSL --retry 3 --retry-delay 5 -k -o "$DEB_FILE" "$DEB_URL"

    echo "Installing OpsRamp Agent..."
    dpkg -i "$DEB_FILE" || true

    echo "Fixing missing dependencies (if any)..."
    apt-get update -y
    apt-get install -f -y

    echo "Installation completed."

    rm -f "$DEB_FILE"
fi

# ----------------------------------------------------
# Configure Agent 
# ----------------------------------------------------
echo "Configuring OpsRamp Agent ..."

if [ -x /opt/opsramp/agent/bin/configure ]; then
    /opt/opsramp/agent/bin/configure \
      -K "$API_KEY" \
      -S "$SECRET_KEY" \
      -s "$SERVER_URL" \
      -F "$INTEGRATION_ID" \
      -L "$LOG_VERIFY"
else
    echo "ERROR: Configure binary not found!"
    exit 1
fi

echo "========== Installation Completed Successfully =========="