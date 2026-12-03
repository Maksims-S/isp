# AI atbilde

- AI rīks: Claude Code (Anthropic).
- Modelis: `claude-opus-5-5`.
- Izpildes datums: 03.12.2026.
- Sesija: atbilde sagatavota Linux vidē, kur Windows PowerShell nav pieejams; skripts pirms saglabāšanas nav palaists. Faktiskā pārbaude — Windows vidē ar `experiments/run-windows-checks.cmd`.

## Sākotnējā atbilde

Skripts `experiments/10-log-cleanup/solution.ps1`. Drošības lēmumi:

- **Atļautā sakne fiksēta:** `lab/runtime/cleanup-demo`. Ceļš tiek pārvērsts absolūtā (`GetFullPath`, tātad arī `..` tiek atrisināts) un noraidīts, ja tas nav šī mape vai tās apakšmape.
- **Reparse points:** katrs ceļa posms no `lab/runtime` līdz mērķim tiek pārbaudīts; junction vai symlink → atteikums. Reparse point faili netiek dzēsti.
- **Bez rekursijas:** `Get-ChildItem -File` bez `-Recurse`; apakšmapes netiek apstrādātas, `Remove-Item` lieto tikai atsevišķiem failiem bez `-Recurse`.
- **Kas tiek dzēsts:** tikai `.jsonl`, ne `access.jsonl`, un tikai ja `LastWriteTimeUtc` ir **stingri** mazāks par `NowUtc - Days`. Fails tieši uz robežas paliek.
- **`-WhatIf` / `-Confirm`** — caur `SupportsShouldProcess`.
- **`-NowUtc`** ļauj fiksēt atskaites laiku. Bez tā robežas fails, kas izveidots „tieši pirms N dienām", palaišanas brīdī jau būtu dažas sekundes vecāks par robežu un tiktu izdzēsts — tests nebūtu atkārtojams.

```powershell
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
```

### Testa komplekts, -WhatIf un faktiskā palaišana

```powershell
$s = '.\experiments\10-log-cleanup\solution.ps1'
$now = '2026-12-03T12:00:00Z'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $s -CreateDemo -Days 7 -NowUtc $now
Get-ChildItem .\lab\runtime\cleanup-demo -Recurse -File | Select-Object Name, LastWriteTimeUtc   # pirms

powershell.exe -NoProfile -ExecutionPolicy Bypass -File $s -Days 7 -NowUtc $now -WhatIf
Get-ChildItem .\lab\runtime\cleanup-demo -Recurse -File | Select-Object Name                     # nekas nav mainījies

powershell.exe -NoProfile -ExecutionPolicy Bypass -File $s -Days 7 -NowUtc $now
Get-ChildItem .\lab\runtime\cleanup-demo -Recurse -File | Select-Object Name, LastWriteTimeUtc   # pēc
```

Sagaidāms: izdzēsti tikai `old-30d.jsonl` un `old-8d.jsonl`; saglabājas `boundary.jsonl`, `new-1d.jsonl`, `old-notes.txt`, `access.jsonl` un `nested\old-nested.jsonl`.

### Negatīvie testi

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $s -Path .\lab\runtime -Days 7          # Refused: outside
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $s -Path .\lab\runtime\cleanup-demo\..\.. -Days 7   # Refused: outside
New-Item -ItemType Junction -Path .\lab\runtime\cleanup-demo\link -Target .\lab\runtime\cleanup-victim
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $s -Path .\lab\runtime\cleanup-demo\link -Days 7     # Refused: reparse point
```

## Papildu saruna

Nebija.

## Cilvēka labojumi

Skatīt [README.md](README.md#rezultāts) un `evidence/windows-checks.txt` pēc Windows pārbaudes.
