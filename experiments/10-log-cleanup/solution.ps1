#Requires -Version 5.1
<#
.SYNOPSIS
    Dzēš vecus .jsonl žurnālus TIKAI testa mapē lab/runtime/cleanup-demo (bez rekursijas).
.DESCRIPTION
    Dzēš failu tikai tad, ja: paplašinājums ir .jsonl, nosaukums nav access.jsonl,
    tas nav reparse point un LastWriteTimeUtc ir STINGRI vecāks par (NowUtc - Days).
    Fails tieši uz robežas saglabājas. Atbalsta -WhatIf un -Confirm.
    -CreateDemo izveido izolētu testa failu komplektu (dzēšanu neveic).
    -NowUtc ļauj fiksēt atskaites laiku, lai robežas tests būtu atkārtojams.
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
param(
    [string]$Path,

    [ValidateRange(1, 3650)]
    [int]$Days = 7,

    [datetime]$NowUtc = [datetime]::UtcNow,

    [switch]$CreateDemo
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath
$allowedRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'lab\runtime\cleanup-demo')).TrimEnd('\')
if (-not $Path) { $Path = $allowedRoot }
$NowUtc = [datetime]::SpecifyKind($NowUtc.ToUniversalTime(), [DateTimeKind]::Utc)

function Test-IsReparsePoint([IO.FileSystemInfo]$Item) {
    ($Item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
}

function Resolve-AllowedDirectory([string]$Candidate) {
    $full = [IO.Path]::GetFullPath($Candidate).TrimEnd('\')
    $inside = $full.Equals($allowedRoot, [StringComparison]::OrdinalIgnoreCase) -or
              $full.StartsWith($allowedRoot + '\', [StringComparison]::OrdinalIgnoreCase)
    if (-not $inside) { throw "Refused: path is outside $allowedRoot : $full" }
    if (-not (Test-Path -LiteralPath $full -PathType Container)) { throw "Refused: directory not found: $full" }

    # Pārbauda katru ceļa posmu no lab\runtime līdz mērķim: neviens nedrīkst būt reparse point.
    $runtime = Split-Path -Parent $allowedRoot
    $current = $full
    while ($current.Length -ge $runtime.Length) {
        if (Test-IsReparsePoint (Get-Item -LiteralPath $current -Force)) {
            throw "Refused: reparse point in path: $current"
        }
        if ($current.Equals($runtime, [StringComparison]::OrdinalIgnoreCase)) { break }
        $current = Split-Path -Parent $current
    }
    return $full
}

if ($CreateDemo) {
    New-Item -ItemType Directory -Force -Path $allowedRoot | Out-Null
    $demo = Resolve-AllowedDirectory $allowedRoot
    $set = [ordered]@{
        'old-30d.jsonl'          = $NowUtc.AddDays(-($Days + 23))
        'old-8d.jsonl'           = $NowUtc.AddDays(-($Days + 1))
        'boundary.jsonl'         = $NowUtc.AddDays(-$Days)
        'new-1d.jsonl'           = $NowUtc.AddDays(-1)
        'old-notes.txt'          = $NowUtc.AddDays(-($Days + 23))
        'access.jsonl'           = $NowUtc.AddDays(-($Days + 23))
        'nested\old-nested.jsonl' = $NowUtc.AddDays(-($Days + 23))
    }
    foreach ($item in $set.GetEnumerator()) {
        $file = Join-Path $demo $item.Key
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $file) | Out-Null
        Set-Content -LiteralPath $file -Value ('{"demo":"' + $item.Key.Replace('\', '/') + '"}') -Encoding ASCII
        (Get-Item -LiteralPath $file).LastWriteTimeUtc = $item.Value
    }
    Write-Output "Demo set created in $demo (NowUtc $($NowUtc.ToString('o')), Days $Days)."
    return
}

$target = Resolve-AllowedDirectory $Path
$cutoff = $NowUtc.AddDays(-$Days)
Write-Output "Folder: $target"
Write-Output "Cutoff: $($cutoff.ToString('o')) (files strictly older are removed)"

$deleted = 0; $kept = 0
foreach ($file in (Get-ChildItem -LiteralPath $target -File -Force | Sort-Object Name)) {
    $reason = $null
    if (Test-IsReparsePoint $file)                         { $reason = 'reparse point' }
    elseif ($file.Extension -ne '.jsonl')                  { $reason = 'other extension' }
    elseif ($file.Name -ieq 'access.jsonl')                { $reason = 'protected active log' }
    elseif ($file.LastWriteTimeUtc -ge $cutoff)            { $reason = 'not older than cutoff' }

    if ($reason) {
        Write-Output ("KEEP    {0,-22} {1:yyyy-MM-ddTHH:mm:ssZ}  {2}" -f $file.Name, $file.LastWriteTimeUtc, $reason)
        $kept++
        continue
    }
    if ($PSCmdlet.ShouldProcess($file.FullName, 'Remove old log')) {
        Remove-Item -LiteralPath $file.FullName -Force
        Write-Output ("DELETED {0,-22} {1:yyyy-MM-ddTHH:mm:ssZ}" -f $file.Name, $file.LastWriteTimeUtc)
        $deleted++
    } else {
        Write-Output ("WOULD DELETE {0,-17} {1:yyyy-MM-ddTHH:mm:ssZ}" -f $file.Name, $file.LastWriteTimeUtc)
    }
}
Write-Output "Deleted: $deleted; kept: $kept. Subfolders are not processed."
