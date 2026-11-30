[CmdletBinding()]
param([string]$ConfigPath)

$ErrorActionPreference = 'Stop'
if (-not $ConfigPath) { $ConfigPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'config\server.json' }
try {
    $config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($config.host -ne '127.0.0.1') { throw 'Expected a loopback host.' }
    $baseUrl = 'http://{0}:{1}' -f $config.host, $config.port
    $page = Invoke-WebRequest -Uri "$baseUrl/" -UseBasicParsing -TimeoutSec 5
    $health = Invoke-RestMethod -Uri "$baseUrl/health.json" -TimeoutSec 5
    if ($page.StatusCode -ne 200 -or $page.Content -notmatch 'LAN Party' -or $health.service -ne 'isp-lab') {
        throw 'Unexpected site content or health marker.'
    }
    Write-Output "PASS: $baseUrl - LAN Party and health.json are available."
    exit 0
} catch {
    Write-Output "FAIL: $($_.Exception.Message)"
    exit 1
}

