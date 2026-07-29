# SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP

$ErrorActionPreference = "Stop"
Write-Host "===== OPSRAMP AGENT DEPLOYMENT STARTED ====="

# -------------------------------------------------------
# 1. CHECK IF ALREADY INSTALLED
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
# 2. AUTO-DETECT PROXY
# -------------------------------------------------------
$ProxyHost = ""
$ProxyPort = ""
$DetectedProxyUrl = ""

# 1. Check environment variables (current session)
foreach ($var in @("https_proxy", "http_proxy", "HTTPS_PROXY", "HTTP_PROXY")) {
    $val = [Environment]::GetEnvironmentVariable($var, "Process")
    if (-not $val) {
        $val = [Environment]::GetEnvironmentVariable($var, "Machine")
    }
    if ($val) {
        $DetectedProxyUrl = $val
        Write-Host "Proxy detected from env ($var): $DetectedProxyUrl"
        break
    }
}

# 2. Check WinHTTP system proxy (netsh)
if (-not $DetectedProxyUrl) {
    $netshOutput = netsh winhttp show proxy 2>$null
    $proxyLine = $netshOutput | Where-Object { $_ -match "Proxy Server" }
    if ($proxyLine -and $proxyLine -notmatch "Direct access") {
        $rawProxy = ($proxyLine -split ":", 2)[1].Trim()
        # netsh format: http=host:port;https=host:port  OR  just host:port
        $httpPart = ($rawProxy -split ";") | Where-Object { $_ -match "^http=" -or $_ -notmatch "=" }
        if ($httpPart) {
            $clean = ($httpPart[0] -replace "^https?=", "").Trim()
            $DetectedProxyUrl = "http://$clean"
            Write-Host "Proxy detected from WinHTTP: $DetectedProxyUrl"
        }
    }
}

# 3. Check IE/System proxy settings in registry
if (-not $DetectedProxyUrl) {
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
    $proxyEnabled = Get-ItemProperty -Path $regPath -Name "ProxyEnable" -ErrorAction SilentlyContinue
    $proxyServer  = Get-ItemProperty -Path $regPath -Name "ProxyServer" -ErrorAction SilentlyContinue
    if ($proxyEnabled.ProxyEnable -eq 1 -and $proxyServer.ProxyServer) {
        $DetectedProxyUrl = "http://$($proxyServer.ProxyServer)"
        Write-Host "Proxy detected from registry (IE settings): $DetectedProxyUrl"
    }
}

# -------------------------------------------------------
# 3. PARSE PROXY URL → HOST / PORT
# -------------------------------------------------------
if ($DetectedProxyUrl) {
    # Strip scheme
    $stripped = $DetectedProxyUrl -replace "^https?://", ""
    # Strip credentials if present (user:pass@host:port)
    if ($stripped -match "@") {
        $stripped = $stripped.Split("@")[-1]
    }
    $stripped = $stripped.TrimEnd("/")
    $parts = $stripped.Split(":")
    $ProxyHost = $parts[0]
    $ProxyPort = if ($parts.Length -gt 1) { $parts[1] } else { "8080" }

    if ($ProxyHost -and $ProxyPort) {
        Write-Host "Proxy parsed → Host: $ProxyHost | Port: $ProxyPort"
    } else {
        Write-Host "WARNING: Could not parse proxy host/port. Falling back to proxyless."
        $ProxyHost = ""
        $ProxyPort = ""
    }
} else {
    Write-Host "No proxy detected. Proceeding with proxyless configuration."
}

# -------------------------------------------------------
# 4. FORCE TLS 1.2
# -------------------------------------------------------
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[System.Net.ServicePointManager]::ServerCertificateValidationCallback = { $true }

# -------------------------------------------------------
# 5. CONFIG
# -------------------------------------------------------
$MSI_URL        = "<%=cypher.read('secret/opsramp/windows/agent-download-url')%>"
$MSI_PATH       = "C:\Windows\Temp\OpsRampAgent.msi"
$CLIENT_ID      = "<%=cypher.read('secret/client-id')%>"
$API_KEY        = "<%=cypher.read('secret/access-key')%>"
$SECRET_KEY     = "<%=cypher.read('secret/secret-key')%>"
$SERVER_URL     = "<%=cypher.read('secret/url')%>"
$INTEGRATION_ID = "<%=cypher.read('secret/Integration-id')%>"
$LOG_VERIFY     = "false"

Write-Host "CLIENT_ID = $CLIENT_ID"

# -------------------------------------------------------
# 6. DOWNLOAD MSI
# -------------------------------------------------------
Write-Host "Downloading OpsRamp installer..."
$webClient = New-Object System.Net.WebClient

if ($ProxyHost) {
    $webClient.Proxy = New-Object System.Net.WebProxy("http://${ProxyHost}:${ProxyPort}")
    $webClient.Proxy.Credentials = [System.Net.CredentialCache]::DefaultCredentials
    Write-Host "Downloading via proxy: http://${ProxyHost}:${ProxyPort}"
} else {
    $webClient.Proxy = $null
    Write-Host "Downloading directly (no proxy)."
}

try {
    $webClient.DownloadFile($MSI_URL, $MSI_PATH)
    Write-Host "Download successful."
} catch {
    Write-Host "Download failed: $($_.Exception.Message)"
    exit 1
}

# -------------------------------------------------------
# 7. BUILD INSTALL ARGUMENTS
# -------------------------------------------------------
if ($ProxyHost) {
    $wrappedArgs = "/silent /apiserver=$SERVER_URL /key=$API_KEY /secret=$SECRET_KEY /clientid=$CLIENT_ID /installedappid=$INTEGRATION_ID /logmonitorable=$LOG_VERIFY /proxyip=$ProxyHost /proxyport=$ProxyPort"
} else {
    $wrappedArgs = "/silent /apiserver=$SERVER_URL /key=$API_KEY /secret=$SECRET_KEY /clientid=$CLIENT_ID /installedappid=$INTEGRATION_ID /logmonitorable=$LOG_VERIFY"
}

$arguments = "/i `"$MSI_PATH`" /quiet WRAPPED_ARGUMENTS=`"$wrappedArgs`""

# -------------------------------------------------------
# 8. INSTALL AGENT
# -------------------------------------------------------
Write-Host "Installing OpsRamp agent..."
$process = Start-Process "msiexec.exe" -ArgumentList $arguments -Wait -PassThru
if ($process.ExitCode -ne 0) {
    Write-Host "Installation failed with exit code $($process.ExitCode)"
    exit 1
}
Write-Host "Installation completed successfully."

# -------------------------------------------------------
# 9. CLEANUP
# -------------------------------------------------------
Remove-Item $MSI_PATH -Force
Write-Host "Installer removed."

Write-Host "===== OPSRAMP AGENT DEPLOYMENT COMPLETED ====="
exit 0