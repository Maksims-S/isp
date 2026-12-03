#Requires -Version 5.1
<#
.SYNOPSIS
    Atjauno 08-backup ZIP arhīvu jaunā izolētā mapē un pārbauda visus SHA-256 pēc manifesta.
.DESCRIPTION
    Režīms 1 (noklusējums): -ArchivePath <zip>
        Atjauno uz lab/runtime/sites/restore-demo-<id>/, pārbauda ceļus un SHA-256,
        izveido konfigurāciju brīvam portam lab/runtime/09-restore/restore-demo-<id>.json.
    Režīms 2: -VerifyPath <atjaunotā mape> -ManifestPath <manifest.json>
        Atkārtoti pārbauda jau atjaunotu mapi (piemēram, pēc apzinātas faila sabojāšanas).
    Izejas kods: 0 — viss sakrīt; 1 — neatbilstība vai kļūda.
    lab/site un citi esoši dati netiek mainīti.
#>
[CmdletBinding(DefaultParameterSetName = 'Restore')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Restore')]
    [string]$ArchivePath,

    [Parameter(Mandatory, ParameterSetName = 'Verify')]
    [string]$VerifyPath,

    [Parameter(Mandatory, ParameterSetName = 'Verify')]
    [string]$ManifestPath
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath
$labRoot = Join-Path $repoRoot 'lab'
$sitesRoot = [IO.Path]::GetFullPath((Join-Path $labRoot 'runtime\sites'))

function Get-Sha256([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Test-SafeRelativePath([string]$Relative) {
    if ([string]::IsNullOrWhiteSpace($Relative)) { return $false }
    if ($Relative.StartsWith('/') -or $Relative.StartsWith('\') -or $Relative.Contains(':')) { return $false }
    foreach ($segment in $Relative.Split(@('/', '\'), [StringSplitOptions]::None)) {
        if ($segment -eq '..' -or $segment -eq '.' -or $segment -eq '') { return $false }
    }
    return $true
}

function Test-RestoredTree([string]$Root, $Manifest) {
    $root = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    $problems = New-Object System.Collections.Generic.List[string]
    $expected = @{}
    foreach ($file in $Manifest.files) { $expected[$file.path] = $file.sha256 }

    foreach ($path in ($expected.Keys | Sort-Object)) {
        $full = Join-Path $root ($path.Replace('/', '\'))
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
            $problems.Add("MISSING  $path")
        } elseif ((Get-Sha256 $full) -ne $expected[$path]) {
            $problems.Add("MISMATCH $path")
        }
    }
    Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
        $relative = $_.FullName.Substring($root.Length).Replace('\', '/')
        if ($relative -ne 'manifest.json' -and -not $expected.ContainsKey($relative)) {
            $problems.Add("EXTRA    $relative")
        }
    }
    Write-Host ("Checked {0} manifest entries." -f $expected.Count)
    if ($problems.Count -eq 0) {
        Write-Host 'RESULT: OK - all files present and SHA-256 match.'
        return $true
    }
    $problems | ForEach-Object { Write-Host $_ }
    Write-Host ("RESULT: FAIL - {0} problem(s)." -f $problems.Count)
    return $false
}

try {
    if ($PSCmdlet.ParameterSetName -eq 'Verify') {
        $manifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $ok = Test-RestoredTree -Root $VerifyPath -Manifest $manifest
        if ($ok) { exit 0 } else { exit 1 }
    }

    $archive = (Resolve-Path -LiteralPath $ArchivePath).ProviderPath
    $id = '{0}-{1}' -f (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ'), [guid]::NewGuid().ToString('N').Substring(0, 6)
    $target = Join-Path $sitesRoot "restore-demo-$id"
    if (Test-Path -LiteralPath $target) { throw "Target already exists: $target" }
    New-Item -ItemType Directory -Path $target | Out-Null
    $targetPrefix = [IO.Path]::GetFullPath($target).TrimEnd('\') + '\'

    $zip = [IO.Compression.ZipFile]::OpenRead($archive)
    try {
        $manifestEntry = $zip.GetEntry('manifest.json')
        if (-not $manifestEntry) { throw 'manifest.json not found in archive.' }
        $reader = New-Object IO.StreamReader($manifestEntry.Open(), [Text.Encoding]::UTF8)
        try { $manifestJson = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $manifest = $manifestJson | ConvertFrom-Json

        foreach ($entry in $zip.Entries) {
            $name = $entry.FullName
            if ($name.EndsWith('/')) { continue }                       # direktoriju ieraksti
            if (-not (Test-SafeRelativePath $name)) { throw "Unsafe path in archive: $name" }
            $destination = [IO.Path]::GetFullPath((Join-Path $target ($name.Replace('/', '\'))))
            if (-not $destination.StartsWith($targetPrefix, [StringComparison]::OrdinalIgnoreCase)) {
                throw "Path escapes restore folder: $name"
            }
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $destination, $false)
        }
    } finally { $zip.Dispose() }

    Write-Output "Restored to: $target"
    $ok = Test-RestoredTree -Root $target -Manifest $manifest
    if (-not $ok) { exit 1 }

    # Brīvs ports: OS piešķir brīvu portu, pēc tam to atbrīvojam serverim.
    $listener = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 0)
    $listener.Start(); $port = $listener.LocalEndpoint.Port; $listener.Stop()

    $configDir = Join-Path $labRoot 'runtime\09-restore'
    New-Item -ItemType Directory -Force -Path $configDir | Out-Null
    $configPath = Join-Path $configDir "restore-demo-$id.json"
    $config = [ordered]@{ host = '127.0.0.1'; port = $port; site_root = "runtime/sites/restore-demo-$id/site" }
    [IO.File]::WriteAllText($configPath, ($config | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))

    Write-Output "Config:      $configPath (port $port)"
    Write-Output "Start:       .\start.cmd -ConfigPath `"$configPath`""
    Write-Output "Check:       .\check.cmd -ConfigPath `"$configPath`""
    exit 0
} catch {
    Write-Output "ERROR: $($_.Exception.Message)"
    exit 1
}
