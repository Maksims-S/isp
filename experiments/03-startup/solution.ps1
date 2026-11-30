<#
.SYNOPSIS
    Preflight checks and foreground launch of lab/server.py (Windows PowerShell 5.1).

.DESCRIPTION
    Repository root is derived from $PSScriptRoot (experiments/03-startup -> root),
    so the script works from any working directory and from paths with spaces.
    Python 3.10+ (standard library only) is required. Nothing is installed and no
    system settings are changed.

    Exit codes:
      10  Python not found or older than 3.10
      11  required file missing (server.py or the config file)
      12  failed to start the Python process
      other  the exit code of server.py is passed through unchanged
             (server.py returns 1 on startup failure, 0 after Ctrl+C)

.PARAMETER PythonPath
    Optional. Python executable (full/relative path or command name).
    If omitted, 'py -3', 'python' and 'python3' are tried in that order.

.PARAMETER ConfigPath
    Optional. Config JSON file. A relative path is resolved against the current
    directory. Default: <repo>\lab\config\server.json
#>
[CmdletBinding()]
param(
    [string]$PythonPath,
    [string]$ConfigPath
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$MinPython = [version]'3.10'

function Write-Err([string]$Message) {
    [Console]::Error.WriteLine("ERROR: $Message")
}

function Stop-Script([int]$Code, [string]$Message) {
    Write-Err $Message
    exit $Code
}

# Quote one argument for a Windows command line (CreateProcess rules).
function ConvertTo-WinArg([string]$Arg) {
    if ($Arg.Length -gt 0 -and $Arg -notmatch '[\s"]') { return $Arg }
    $s = $Arg -replace '(\\*)"', '$1$1\"'
    $s = $s -replace '(\\+)$', '$1$1'
    return '"' + $s + '"'
}

function Join-WinArgs([string[]]$ArgumentsToQuote) {
    return (($ArgumentsToQuote | ForEach-Object { ConvertTo-WinArg $_ }) -join ' ')
}

# Runs "<exe> <prefix> -c <code>" and returns [version] or $null on any problem.
function Get-PythonVersion([string]$Exe, [string[]]$Prefix) {
    $code = 'import sys;print(sys.version_info[0],sys.version_info[1],sys.version_info[2])'
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $Exe
    $psi.Arguments = Join-WinArgs (@($Prefix) + @('-c', $code))
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $proc = $null
    try {
        $proc = [System.Diagnostics.Process]::Start($psi)
        $outTask = $proc.StandardOutput.ReadToEndAsync()
        $errTask = $proc.StandardError.ReadToEndAsync()
        if (-not $proc.WaitForExit(15000)) {
            try { $proc.Kill() } catch { }
            return $null
        }
        $proc.WaitForExit()
        if ($proc.ExitCode -ne 0) { return $null }
        $text = $outTask.Result.Trim()
        if ($text -match '^(\d+)\s+(\d+)\s+(\d+)$') {
            return [version]("{0}.{1}.{2}" -f $Matches[1], $Matches[2], $Matches[3])
        }
        return $null
    }
    catch {
        return $null   # e.g. file not found, not executable, Store alias stub
    }
    finally {
        if ($null -ne $proc) { $proc.Dispose() }
    }
}

function Resolve-Executable([string]$Name) {
    if (Test-Path -LiteralPath $Name -PathType Leaf) {
        return (Resolve-Path -LiteralPath $Name).ProviderPath
    }
    $cmd = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    return $null
}

# ---------------------------------------------------------------- paths
if ([string]::IsNullOrEmpty($PSScriptRoot)) {
    Stop-Script 11 'Cannot determine script location ($PSScriptRoot is empty). Run the script from a file.'
}

$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$serverPy = Join-Path $repoRoot 'lab\server.py'

if ($PSBoundParameters.ContainsKey('ConfigPath') -and -not [string]::IsNullOrWhiteSpace($ConfigPath)) {
    if (-not [System.IO.Path]::IsPathRooted($ConfigPath)) {
        $base = (Get-Location -PSProvider FileSystem).ProviderPath
        $ConfigPath = Join-Path $base $ConfigPath
    }
    $configFull = [System.IO.Path]::GetFullPath($ConfigPath)
}
else {
    $configFull = Join-Path $repoRoot 'lab\config\server.json'
}

# ---------------------------------------------------------------- required files
if (-not (Test-Path -LiteralPath $serverPy -PathType Leaf)) {
    Stop-Script 11 "Required file not found: $serverPy"
}
if (-not (Test-Path -LiteralPath $configFull -PathType Leaf)) {
    Stop-Script 11 "Config file not found: $configFull"
}

# ---------------------------------------------------------------- Python
$candidates = @()   # each item: @{ Exe = ...; Prefix = @(...) }
if ($PSBoundParameters.ContainsKey('PythonPath') -and -not [string]::IsNullOrWhiteSpace($PythonPath)) {
    $resolved = Resolve-Executable $PythonPath
    if (-not $resolved) {
        Stop-Script 10 "Python executable not found: $PythonPath"
    }
    $candidates += @{ Exe = $resolved; Prefix = @() }
}
else {
    $py = Resolve-Executable 'py'
    if ($py) { $candidates += @{ Exe = $py; Prefix = @('-3') } }
    foreach ($name in 'python', 'python3') {
        $found = Resolve-Executable $name
        if ($found) { $candidates += @{ Exe = $found; Prefix = @() } }
    }
}

if ($candidates.Count -eq 0) {
    Stop-Script 10 'Python not found (tried: py -3, python, python3). Use -PythonPath to specify it.'
}

$chosen = $null
$chosenVersion = $null
$tooOld = @()
foreach ($c in $candidates) {
    $v = Get-PythonVersion $c.Exe $c.Prefix
    if ($null -eq $v) { continue }
    if ($v -ge $MinPython) {
        $chosen = $c
        $chosenVersion = $v
        break
    }
    $tooOld += ("{0} ({1})" -f $c.Exe, $v)
}

if ($null -eq $chosen) {
    if ($tooOld.Count -gt 0) {
        Stop-Script 10 ("Python {0}+ is required, found only: {1}" -f $MinPython, ($tooOld -join '; '))
    }
    Stop-Script 10 'Found Python candidates cannot be run (for example a Microsoft Store stub). Use -PythonPath.'
}

# ---------------------------------------------------------------- launch
Write-Host "Repository root : $repoRoot"
Write-Host "Python          : $($chosen.Exe) $($chosen.Prefix -join ' ') [$chosenVersion]"
Write-Host "Server script   : $serverPy"
Write-Host "Config          : $configFull"
Write-Host 'Starting server (Ctrl+C to stop)...'

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $chosen.Exe
$psi.Arguments = Join-WinArgs (@($chosen.Prefix) + @($serverPy, '--config', $configFull))
$psi.WorkingDirectory = $repoRoot
$psi.UseShellExecute = $false   # child shares this console: foreground, Ctrl+C reaches it

$process = $null
try {
    $process = [System.Diagnostics.Process]::Start($psi)
}
catch {
    Stop-Script 12 "Failed to start Python: $($_.Exception.Message)"
}

$exitCode = 1
try {
    $process.WaitForExit()
}
finally {
    # Runs also when Ctrl+C stops the script: preserve the child's exit code.
    if (-not $process.HasExited) {
        try { [void]$process.WaitForExit(10000) } catch { }
    }
    if ($process.HasExited) {
        $exitCode = $process.ExitCode
    }
    else {
        try { $process.Kill() } catch { }
    }
    $process.Dispose()
    exit $exitCode
}
