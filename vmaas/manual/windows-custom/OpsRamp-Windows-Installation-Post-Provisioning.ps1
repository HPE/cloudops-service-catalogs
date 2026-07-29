# SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP

$ErrorActionPreference = "Stop"

Write-Host "===== OPSRAMP AGENT DEPLOYMENT STARTED ====="

# -------------------------------------------------------
# CHECK IF OPSRAMP ALREADY INSTALLED
# -------------------------------------------------------

Write-Host "Checking if OpsRamp Agent is already installed..."

$service = Get-Service -Name "opsramp-agent" -ErrorAction SilentlyContinue

if ($service) {
    Write-Host "OpsRamp already installed. Skipping installation."
    exit 0
}

$installed = Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like "*OpsRamp*" }

if ($installed) {
    Write-Host "OpsRamp already installed. Skipping installation."
    exit 0
}

Write-Host "OpsRamp not found. Proceeding with installation..."

# -------------------------------------------------------
# MANUAL PROXY CONFIGURATION
# -------------------------------------------------------

#$ProxyHost = ""
#$ProxyPort = ""

#Write-Host "Setting WinHTTP system proxy..."
#netsh winhttp set proxy proxy-server="http=${ProxyHost}:${ProxyPort};https=${ProxyHost}:${ProxyPort}"

#Write-Host "Setting environment variables..."
#[Environment]::SetEnvironmentVariable("http_proxy",  "http://${ProxyHost}:${ProxyPort}", "Machine")
#[Environment]::SetEnvironmentVariable("https_proxy", "http://${ProxyHost}:${ProxyPort}", "Machine")

#$env:http_proxy  = "http://${ProxyHost}:${ProxyPort}"
#$env:https_proxy = "http://${ProxyHost}:${ProxyPort}"

#Write-Host "Proxy configured to ${ProxyHost}:${ProxyPort}"

# -------------------------------------------------------
# FORCE TLS 1.2
# -------------------------------------------------------

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[System.Net.ServicePointManager]::ServerCertificateValidationCallback = {$true}

# -------------------------------------------------------
# CYPHER CONFIG (FROM MORPHEUS)
# -------------------------------------------------------

$MSI_URL = "<%=cypher.read('secret/opsramp/windows/agent-download-url')%>"
$MSI_PATH = "C:\Windows\Temp\OpsRampAgent.msi"

$CLIENT_ID      = "<%=cypher.read('secret/client-id')%>"
$API_KEY        = "<%=cypher.read('secret/access-key')%>"
$SECRET_KEY     = "<%=cypher.read('secret/secret-key')%>"
$SERVER_URL     = "<%=cypher.read('secret/url')%>"
$INTEGRATION_ID = "<%=cypher.read('secret/Integration-id')%>"
$LOG_VERIFY     = "false"


# -------------------------------------------------------
# DOWNLOAD MSI
# -------------------------------------------------------

Write-Host "Downloading OpsRamp installer..."

$webClient = New-Object System.Net.WebClient
#$webClient.Proxy = New-Object System.Net.WebProxy("http://${ProxyHost}:${ProxyPort}")
#$webClient.Proxy.Credentials = [System.Net.CredentialCache]::DefaultCredentials

try {
    $webClient.DownloadFile($MSI_URL, $MSI_PATH)
    Write-Host "Download successful."
}
catch {
    Write-Host "Download failed: $($_.Exception.Message)"
    exit 1
}

# -------------------------------------------------------
# BUILD INSTALL ARGUMENTS
# -------------------------------------------------------

$wrappedArgs = "/silent /apiserver=$SERVER_URL /key=$API_KEY /secret=$SECRET_KEY /clientid=$CLIENT_ID /installedappid=$INTEGRATION_ID /logmonitorable=$LOG_VERIFY"

#$arguments = "/i `"$MSI_PATH`" /quiet WRAPPED_ARGUMENTS=`"$wrappedArgs`""

# -------------------------------------------------------
# INSTALL AGENT
# -------------------------------------------------------
Write-Host "Waiting 60 seconds for Windows services to stabilize..."
Start-Sleep -Seconds 60

$maxRetries = 3
$retryDelay = 30
$exitCode   = -1

for ($attempt = 1; $attempt -le $maxRetries; $attempt++) {
    Write-Host "Install attempt $attempt of $maxRetries..."

    $logPath  = "C:\Windows\Temp\OpsRampInstall_attempt${attempt}.log"
    $arguments = "/i `"$MSI_PATH`" /quiet WRAPPED_ARGUMENTS=`"$wrappedArgs`" /log `"$logPath`""

    $process = Start-Process "msiexec.exe" -ArgumentList $arguments -Wait -PassThru
    $exitCode = $process.ExitCode

    Write-Host "Attempt $attempt exit code: $exitCode"

    if ($exitCode -eq 0) {
        Write-Host "Installation succeeded on attempt $attempt."
        break
    }

    # Handle false 1603 - check if service actually installed
    $svc = Get-Service -Name "opsramp-agent" -ErrorAction SilentlyContinue
    if ($svc) {
        Write-Host "OpsRamp service found despite exit code $exitCode. Treating as success."
        $exitCode = 0
        break
    }

    if (Test-Path $logPath) {
        Write-Host "--- MSI Log (last 20 lines) ---"
        Get-Content $logPath -Tail 20 | ForEach-Object { Write-Host $_ }
        Write-Host "--------------------------------"
    }

    if ($attempt -lt $maxRetries) {
        Write-Host "Retrying in $retryDelay seconds..."
        Start-Sleep -Seconds $retryDelay
    }
}

if ($exitCode -ne 0) {
    Write-Host "Installation failed after $maxRetries attempts. Last exit code: $exitCode"
    exit 1
}

Write-Host "Installation completed successfully."
# -------------------------------------------------------
# CLEANUP
# -------------------------------------------------------

Remove-Item $MSI_PATH -Force
Write-Host "Installer removed."

Write-Host "===== OPSRAMP AGENT DEPLOYMENT COMPLETED ====="
exit 0
