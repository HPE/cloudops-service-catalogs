#!/bin/bash
set -euo pipefail

# SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP

MORPHEUS_HOST_RAW="<%=morpheus.applianceUrl%>"
MORPHEUS_HOST="${MORPHEUS_HOST_RAW#https://}"
MORPHEUS_HOST="${MORPHEUS_HOST#http://}"
MORPHEUS_HOST="${MORPHEUS_HOST%/}"
MORPHEUS_API_TOKEN="<%=morpheus.apiAccessToken%>"

# INPUTS provided by the catalog form (map these to your actual custom option codes)
SELECTED_POLICY="<%=customOptions.backupPolicy%>"
NEW_VM_NAME="<%=customOptions.vmName%>"


# Tunables
MAX_DISCOVERY_RETRIES=20
RETRY_INTERVAL_SECONDS=15

log()  { echo "[INFO]  $*"; }
fail() { echo "[ERROR] $*" >&2; exit 1; }


log "Resolving requesting tenant via Morpheus whoami..."

WHOAMI_RESPONSE=$(curl -sk -X GET "https://${MORPHEUS_HOST}/api/whoami" \
  -H "Authorization: Bearer ${MORPHEUS_API_TOKEN}" \
  -H "Accept: application/json")


TENANT_ACCOUNT_NAME=$(echo "$WHOAMI_RESPONSE" | jq -r '.user.account.name // empty')

if [ -z "$TENANT_ACCOUNT_NAME" ]; then
  fail "Could not resolve tenant account name from Morpheus whoami. Response: ${WHOAMI_RESPONSE}"
fi
log "Resolved tenant: ${TENANT_ACCOUNT_NAME}"


log "Setting Commvault connection details (test mode)..."

CV_HOST="<%=cypher.read('secret/commvault/host')%>"
CV_COMMCELL="<%=cypher.read('secret/commvault/commcell')%>"
CV_USERNAME="<%=cypher.read('secret/commvault/username')%>"
CV_PASSWORD_RAW="<%=cypher.read('secret/commvault/password')%>"
CV_RESOLVE_IP="<%=cypher.read('secret/commvault/resolve-ip')%>"

[ -z "$CV_HOST" ]         && fail "CV_HOST is empty."
[ -z "$CV_RESOLVE_IP" ] && fail "CV_RESOLVE_IP is empty."
[ -z "$CV_COMMCELL" ]     && fail "CV_COMMCELL is empty."
[ -z "$CV_USERNAME" ]     && fail "CV_USERNAME is empty."
[ -z "$CV_PASSWORD_RAW" ] && fail "CV_PASSWORD_RAW is empty."

log "Commvault connection details set (host: ${CV_HOST})."


log "Logging in to Commvault as ${CV_USERNAME}..."

CV_PASSWORD_B64=$(printf '%s' "$CV_PASSWORD_RAW" | base64 -w 0)


LOGIN_RESPONSE=$(curl -sk --resolve "${CV_HOST}:443:${CV_RESOLVE_IP}" \
  -X POST "https://${CV_HOST}/commandcenter/api/Login" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d "{\"username\": \"${CV_USERNAME}\", \"password\": \"${CV_PASSWORD_B64}\", \"commcell\": \"${CV_COMMCELL}\"}")

log "DEBUG raw LOGIN_RESPONSE: ${LOGIN_RESPONSE}"

AUTH_HEADER=$(echo "$LOGIN_RESPONSE" | jq -r '.token // empty')
[ -z "$AUTH_HEADER" ] && fail "Commvault login failed — no token returned. Response: ${LOGIN_RESPONSE}"
log "Commvault login successful."


log "Resolving Commvault Client for tenant '${TENANT_ACCOUNT_NAME}'..."

CLIENT_LIST=$(curl -sk --resolve "${CV_HOST}:443:${CV_RESOLVE_IP}" \
  -X GET "https://${CV_HOST}/webconsole/api/Client" \
  -H "Authtoken: ${AUTH_HEADER}" -H "Accept: application/json")

CLIENT_ID=$(echo "$CLIENT_LIST" | jq -r --arg NAME "$TENANT_ACCOUNT_NAME" \
  '.clientProperties[] | select(.client.clientEntity.clientName == $NAME) | .client.clientEntity.clientId' \
  | head -n1)

if [ -z "$CLIENT_ID" ] || [ "$CLIENT_ID" == "null" ]; then
  fail "No Commvault Client found matching tenant '${TENANT_ACCOUNT_NAME}'. Onboarding incomplete — confirm hypervisor registration for this tenant."
fi
log "Resolved Client ID: ${CLIENT_ID}"


EXPECTED_SUBCLIENT_NAME="HVM_${TENANT_ACCOUNT_NAME}_${SELECTED_POLICY}"


log "Resolving VM Group for Client ID ${CLIENT_ID} matching '${EXPECTED_SUBCLIENT_NAME}'..."

SUBCLIENT_LIST=$(curl -sk --resolve "${CV_HOST}:443:${CV_RESOLVE_IP}" \
  -X GET "https://${CV_HOST}/webconsole/api/Subclient?clientId=${CLIENT_ID}" \
  -H "Authtoken: ${AUTH_HEADER}" -H "Accept: application/json")

SUBCLIENT_ID=$(echo "$SUBCLIENT_LIST" | jq -r --arg NAME "$EXPECTED_SUBCLIENT_NAME" \
  '.subClientProperties[] | select(.subClientEntity.subclientName == $NAME) | .subClientEntity.subclientId' \
  | head -n1)

if [ -z "$SUBCLIENT_ID" ] || [ "$SUBCLIENT_ID" == "null" ]; then
  fail "No VM Group '${EXPECTED_SUBCLIENT_NAME}' found under Client ID ${CLIENT_ID}. Onboarding incomplete."
fi
log "Resolved Subclient (VM Group) ID: ${SUBCLIENT_ID}"


log "Refreshing and checking for VM '${NEW_VM_NAME}' in VM Group '${EXPECTED_SUBCLIENT_NAME}'..."

VM_UUID=""

for attempt in $(seq 1 "$MAX_DISCOVERY_RETRIES"); do

  log "Refreshing Commvault VM Groups - attempt ${attempt}/${MAX_DISCOVERY_RETRIES}..."

  REFRESH_RESPONSE=$(curl -sk --resolve "${CV_HOST}:443:${CV_RESOLVE_IP}" \
    -X GET "https://${CV_HOST}/commandcenter/proxy/v4/VMGroups?hypervisorId=${CLIENT_ID}&start=0&limit=20&fl=subClientProperties&hardRefresh=true" \
    -H "Authtoken: ${AUTH_HEADER}" \
    -H "Accept: application/json")

  if [ -z "$REFRESH_RESPONSE" ]; then
    fail "Commvault VM Group refresh returned an empty response."
  fi

  log "Commvault VM Group refresh completed successfully."

  sleep 5

  VM_LIST=$(curl -sk --resolve "${CV_HOST}:443:${CV_RESOLVE_IP}" \
    -X GET "https://${CV_HOST}/webconsole/api/VM" \
    -H "Authtoken: ${AUTH_HEADER}" \
    -H "Accept: application/json")

  VM_UUID=$(echo "$VM_LIST" | jq -r --arg NAME "$NEW_VM_NAME" --arg SUBID "$SUBCLIENT_ID" \
    '[.. | objects | select(.name? == $NAME and .subclientId? == ($SUBID | tonumber)) | .strGUID] | .[0] // empty' \
    2>/dev/null || echo "")

  if [ -n "$VM_UUID" ] && [ "$VM_UUID" != "null" ]; then
    log "VM discovered on attempt ${attempt}. UUID: ${VM_UUID}"
    break
  fi

  log "Attempt ${attempt}/${MAX_DISCOVERY_RETRIES}: VM not yet visible after refresh. Retrying in ${RETRY_INTERVAL_SECONDS}s..."

  sleep "$RETRY_INTERVAL_SECONDS"

done

if [ -z "$VM_UUID" ] || [ "$VM_UUID" == "null" ]; then
  fail "VM '${NEW_VM_NAME}' was not discovered into VM Group '${EXPECTED_SUBCLIENT_NAME}' after ${MAX_DISCOVERY_RETRIES} attempts. Protection onboarding incomplete."
fi

log "Triggering initial backup for VM UUID ${VM_UUID}..."

BACKUP_RESPONSE=$(curl -sk --resolve "${CV_HOST}:443:${CV_RESOLVE_IP}" \
  -X POST "https://${CV_HOST}/commandcenter/api/v2/vsa/vm/${VM_UUID}/backup?backupLevel=FULL&notifyUserOnJobCompletion=true" \
  -H "Authtoken: ${AUTH_HEADER}" -H "Content-Type: application/json" \
  -d '{"backupLevel": "FULL", "isSpHasInLineCopy": false, "runIncrementalBackup": true}')

log "Backup trigger call completed."

JOB_ID=$(echo "$BACKUP_RESPONSE" | jq -r '.jobIds[0] // .jobId // empty' 2>/dev/null || echo "")

if [ -z "$JOB_ID" ] || [ "$JOB_ID" == "null" ]; then
  JOB_ID=$(echo "$BACKUP_RESPONSE" | grep -oP 'jobIds val="\K[0-9]+' | head -n1)
fi

if [ -z "$JOB_ID" ]; then
  fail "Backup trigger call did not return a Job ID. Response: ${BACKUP_RESPONSE}"
fi

log "Backup job triggered successfully. Job ID: ${JOB_ID}"


echo "{\"tenant\": \"${TENANT_ACCOUNT_NAME}\", \"clientId\": \"${CLIENT_ID}\", \"subclientId\": \"${SUBCLIENT_ID}\", \"vmUuid\": \"${VM_UUID}\", \"jobId\": \"${JOB_ID}\"}"