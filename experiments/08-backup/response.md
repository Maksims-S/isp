# AI atbilde

- AI rīks: Claude Code (Anthropic).
- Modelis: `claude-opus-5-5`.
- Izpildes datums: 03.12.2026.
- Sesija: atbilde sagatavota Linux vidē, kur Windows PowerShell nav pieejams; skripts pirms saglabāšanas nav palaists. Faktiskā pārbaude — Windows vidē ar `experiments/run-windows-checks.cmd`.

## Sākotnējā atbilde

Zemāk ir skripts `experiments/08-backup/solution.ps1`. Galvenie lēmumi:

- **ZIP veido ar `System.IO.Compression.ZipArchive`, nevis `Compress-Archive`.** Windows PowerShell 5.1 `Compress-Archive` ieraksta ceļus ar `\`, ko citi rīki var nolasīt nepareizi, un tam nav kontroles pār pārrakstīšanu. Šeit ieraksti vienmēr ir `site/...` un `config/...` ar `/`.
- **Nepārraksta.** Nosaukumā ir UTC laiks ar milisekundēm un nejaušs ID, un fails tiek atvērts ar `FileMode.CreateNew` — ja tāds jau eksistētu, notiktu kļūda, nevis pārrakstīšana.
- **Tikai `lab/site` un `lab/config`.** Skripts neskatās citur, tāpēc `.git`, `lab/runtime` un darba rīki nevar nokļūt arhīvā. Reparse points (junction/symlink) tiek izlaisti.
- **Manifests** `manifest.json` ir arhīvā un tā kopija blakus arhīvam (`<nosaukums>.manifest.json`): relatīvais ceļš, izmērs un SHA-256 katram sākotnējam failam.
- **Atstarpes ceļos** atbalstītas, jo visur lieto `-LiteralPath` un .NET ceļus bez virkņu salīmēšanas komandrindā.
- **Pārlūka izlase nav iekļauta.** Tā glabājas pārlūka `localStorage`, nevis failos; manifestā tas norādīts laukā `note`.

```powershell
#Requires -Version 5.1
<#
.SYNOPSIS
    Izveido LAN Party vietnes (lab/site) un konfigurācijas (lab/config) ZIP rezerves kopiju ar SHA-256 manifestu.
.DESCRIPTION
    Arhīvs: lab/runtime/backups/lan-party-<UTC laiks>-<id>.zip. Arhīvā ir site/..., config/... un manifest.json.
    Tas pats manifests saglabāts blakus arhīvam kā <nosaukums>.manifest.json.
    Esošs arhīvs netiek pārrakstīts. .git, lab/runtime un citi faili netiek iekļauti.
    Pārlūka izlase (localStorage) glabājas pārlūkā un šajā kopijā NEietilpst.
#>
[CmdletBinding()]
param(
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath
$labRoot = Join-Path $repoRoot 'lab'
$runtimeRoot = [IO.Path]::GetFullPath((Join-Path $labRoot 'runtime'))
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $runtimeRoot 'backups' }
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
if (-not $OutputDirectory.StartsWith($runtimeRoot.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw "OutputDirectory must be inside lab\runtime: $OutputDirectory"
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

# Avoti: tikai šīs divas mapes; arhīva prefikss = mapes nosaukums.
$sources = @(
    @{ Prefix = 'site';   Path = Join-Path $labRoot 'site' },
    @{ Prefix = 'config'; Path = Join-Path $labRoot 'config' }
)

$files = New-Object System.Collections.Generic.List[object]
foreach ($source in $sources) {
    $base = [IO.Path]::GetFullPath($source.Path).TrimEnd('\') + '\'
    if (((Get-Item -LiteralPath $base -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw "Source is a reparse point: $base"
    }
    Get-ChildItem -LiteralPath $base -Recurse -File -Force | Sort-Object FullName | ForEach-Object {
        if (($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
            Write-Warning "Skipped reparse point: $($_.FullName)"
            return
        }
        $relative = $_.FullName.Substring($base.Length).Replace('\', '/')
        $files.Add([pscustomobject]@{
            path   = '{0}/{1}' -f $source.Prefix, $relative
            size   = $_.Length
            sha256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            full   = $_.FullName
        })
    }
}
if ($files.Count -eq 0) { throw 'No files found to back up.' }

$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssfffZ')
$id = [guid]::NewGuid().ToString('N').Substring(0, 8)
$name = "lan-party-$stamp-$id"
$zipPath = Join-Path $OutputDirectory "$name.zip"
$manifestPath = Join-Path $OutputDirectory "$name.manifest.json"

$manifest = [ordered]@{
    format      = 'isp-lab-backup/1'
    created_utc = (Get-Date).ToUniversalTime().ToString('o')
    archive     = "$name.zip"
    note        = 'Browser favourites (localStorage) are not included.'
    files       = @($files | ForEach-Object { [ordered]@{ path = $_.path; size = $_.size; sha256 = $_.sha256 } })
}
$manifestJson = $manifest | ConvertTo-Json -Depth 5

# FileMode.CreateNew: ja fails jau eksistē, notiek kļūda, nevis pārrakstīšana.
$stream = New-Object IO.FileStream($zipPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
try {
    $zip = New-Object IO.Compression.ZipArchive($stream, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            $entry = $zip.CreateEntry($file.path, [IO.Compression.CompressionLevel]::Optimal)
            $out = $entry.Open()
            $in = [IO.File]::OpenRead($file.full)
            try { $in.CopyTo($out) } finally { $in.Dispose(); $out.Dispose() }
        }
        $entry = $zip.CreateEntry('manifest.json')
        $writer = New-Object IO.StreamWriter($entry.Open(), (New-Object Text.UTF8Encoding($false)))
        try { $writer.Write($manifestJson) } finally { $writer.Dispose() }
    } finally { $zip.Dispose() }
} finally { $stream.Dispose() }

[IO.File]::WriteAllText($manifestPath, $manifestJson, (New-Object Text.UTF8Encoding($false)))

Write-Output "Archive:  $zipPath"
Write-Output "Manifest: $manifestPath"
Write-Output ("Files:    {0} ({1} bytes)" -f $files.Count, ($files | Measure-Object size -Sum).Sum)
```

### Palaišana

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\experiments\08-backup\solution.ps1
```

### Kā pārbaudīt arhīvu un manifestu

```powershell
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = Get-ChildItem .\lab\runtime\backups\*.zip | Sort-Object LastWriteTime | Select-Object -Last 1
$manifest = Get-Content ($zip.FullName -replace '\.zip$', '.manifest.json') -Raw | ConvertFrom-Json
$archive = [IO.Compression.ZipFile]::OpenRead($zip.FullName)
$sha = [Security.Cryptography.SHA256]::Create()
foreach ($file in $manifest.files) {
    $s = $archive.GetEntry($file.path).Open()
    $h = -join ($sha.ComputeHash($s) | ForEach-Object { $_.ToString('x2') }); $s.Dispose()
    '{0}  {1}' -f ($(if ($h -eq $file.sha256) { 'OK  ' } else { 'FAIL' })), $file.path
}
$archive.Dispose()
```

Papildus: salīdzini ierakstu sarakstu ar `Get-ChildItem lab\site, lab\config -Recurse -File` un pārliecinies, ka nav ierakstu, kas sākas ar `runtime/` vai `.git`. Palaid skriptu otrreiz — jāparādās otram arhīvam, un pirmā arhīva SHA-256 nedrīkst mainīties.

## Papildu saruna

Nebija.

## Cilvēka labojumi

Skatīt [README.md](README.md#rezultāts) un `evidence/windows-checks.txt` pēc Windows pārbaudes.
