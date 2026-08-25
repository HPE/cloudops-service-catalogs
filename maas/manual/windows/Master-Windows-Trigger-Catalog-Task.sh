#!/bin/bash
# SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP
set -euo pipefail

MORPHEUS_HOST_RAW="<%=morpheus.applianceUrl%>"
MORPHEUS_HOST="${MORPHEUS_HOST_RAW#https://}"
MORPHEUS_HOST="${MORPHEUS_HOST#http://}"
MORPHEUS_HOST="${MORPHEUS_HOST%/}"

API_TOKEN="<%=morpheus.apiAccessToken%>"
TASK_ID="<TASK_ID>"   # Replace with the imported Morpheus Task ID

INSTID="<%=customOptions.instid%>"

if [[ "$TASK_ID" == "<TASK_ID>" ]]; then
    echo "ERROR: Please update TASK_ID with the imported Morpheus Task ID."
    exit 1
fi

# Determine which instance ID to use
if [[ -n "$INSTID" ]]; then
  INSTANCE_ID="$INSTID"
else
  echo "ERROR: No Instance ID provided"
  exit 1
fi

echo "Using Instance ID: $INSTANCE_ID"

curl -k -X POST \
  "https://${MORPHEUS_HOST}/api/tasks/$TASK_ID/execute" \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
        \"job\": {
          \"targetType\": \"instance\",
          \"instances\": [$INSTANCE_ID]
        }
      }" | jq .

echo "Task execution request sent."