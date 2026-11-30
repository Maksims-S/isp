[CmdletBinding()]
param(
    [string]$ConfigPath,
    [string]$PythonPath
)

$ErrorActionPreference = 'Stop'
$labRoot = Split-Path -Parent $PSScriptRoot
if (-not $ConfigPath) { $ConfigPath = Join-Path $labRoot 'config\server.json' }
if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    throw "Configuration not found: $ConfigPath"
}

$candidates = @()
if ($PythonPath) {
    $candidates += @{ Exe = $PythonPath; Args = @() }
} else {
    foreach ($name in @('py', 'python', 'python3')) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command -and $command.Source -notlike '*\WindowsApps\*') {
            $prefix = @()
            if ($name -eq 'py') { $prefix = @('-3') }
            $candidates += @{ Exe = $command.Source; Args = $prefix }
        }
    }
    $localPythonRoot = Join-Path $env:LOCALAPPDATA 'Programs\Python'
    if (Test-Path -LiteralPath $localPythonRoot) {
        Get-ChildItem -LiteralPath $localPythonRoot -Directory | Sort-Object Name -Descending | ForEach-Object {
            $exe = Join-Path $_.FullName 'python.exe'
            if (Test-Path -LiteralPath $exe) { $candidates += @{ Exe = $exe; Args = @() } }
        }
    }
}

$python = $null
foreach ($candidate in $candidates) {
    $exe = $candidate.Exe
    $prefix = $candidate.Args
    try {
        & $exe @prefix -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' 2>$null
        if ($LASTEXITCODE -eq 0) { $python = $candidate; break }
    } catch { continue }
}
if (-not $python) {
    throw 'Python 3.10+ not found. Install Python from python.org, or pass -PythonPath C:\path\python.exe.'
}
$exe = $python.Exe
$prefix = $python.Args
& $exe @prefix -u (Join-Path $labRoot 'server.py') --config $ConfigPath
exit $LASTEXITCODE

