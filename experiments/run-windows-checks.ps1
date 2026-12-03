#Requires -Version 5.1
<#
.SYNOPSIS
    Izpilda eksperimentu 07–10 Windows pārbaudes un saglabā faktisko izvadi katra eksperimenta evidence/windows-checks.txt.
.DESCRIPTION
    Palaišana no repozitorija saknes:  .\experiments\run-windows-checks.cmd
    Visi testa faili tiek veidoti zem lab\runtime\ (Git to ignorē). lab\site un lab\config netiek mainīti.
    Izejas kods 0 — visas pārbaudes sekmīgas, 1 — kāda neizdevās.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).ProviderPath
Set-Location -LiteralPath $repo
$runtime = Join-Path $repo 'lab\runtime'
New-Item -ItemType Directory -Force -Path $runtime | Out-Null
$script:failures = 0

# ---------- palīgfunkcijas ----------
$script:log = $null
function Start-Log([string]$Title) {
    $script:log = New-Object System.Collections.Generic.List[string]
    Write-Log $Title
    Write-Log ('Datums (UTC): {0}' -f (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss'))
    Write-Log "Stenda komits: $script:commit"
    Write-Log "Windows PowerShell: $($PSVersionTable.PSVersion); OS: $([Environment]::OSVersion.VersionString); Python: $script:pythonVersion"
    Write-Log ''
}
function Write-Log([string]$Text) {
    $clean = $Text.Replace($repo, '<repo>')
    $script:log.Add($clean)
    Write-Host $clean
}
function Save-Log([string]$Experiment) {
    $dir = Join-Path $repo "experiments\$Experiment\evidence"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    [IO.File]::WriteAllLines((Join-Path $dir 'windows-checks.txt'), $script:log, (New-Object Text.UTF8Encoding($false)))
}
function Test-Check([string]$Name, [bool]$Condition, [string]$Detail = '') {
    if ($Condition) { Write-Log "PASS: $Name $Detail" } else { Write-Log "FAIL: $Name $Detail"; $script:failures++ }
}
function Invoke-Script([string]$Script, [string[]]$Arguments) {
    Write-Log ("> powershell.exe -File {0} {1}" -f $Script, ($Arguments -join ' '))
    $ErrorActionPreference = 'Continue'
    $output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Script @Arguments 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE
    foreach ($line in $output) { Write-Log "  $line" }
    Write-Log "  [izejas kods: $code]"
    return [pscustomobject]@{ Code = $code; Output = ($output -join "`n") }
}
function Get-Sha([string]$Path) { (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() }
function Get-TreeHashes([string]$Root) {
    $base = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    $map = @{}
    Get-ChildItem -LiteralPath $base -Recurse -File -Force | ForEach-Object {
        $map[$_.FullName.Substring($base.Length).Replace('\', '/')] = Get-Sha $_.FullName
    }
    return $map
}
function Get-FreePort {
    $l = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 0); $l.Start()
    $p = $l.LocalEndpoint.Port; $l.Stop(); return $p
}

$ErrorActionPreference = 'Continue'
$script:commit = try { (& git rev-parse HEAD 2>$null) } catch { 'git nav pieejams' }
if (-not $script:commit) { $script:commit = 'git nav pieejams' }
$script:pythonVersion = 'nav atrasts'
foreach ($candidate in @(@('py', '-3'), @('python'))) {
    if (Get-Command $candidate[0] -ErrorAction SilentlyContinue) {
        $args2 = @($candidate | Select-Object -Skip 1) + '--version'
        $v = & $candidate[0] @args2 2>&1
        if ($LASTEXITCODE -eq 0) { $script:pythonVersion = "$v"; break }
    }
}
$ErrorActionPreference = 'Stop'
$siteBefore = Get-TreeHashes (Join-Path $repo 'lab\site')
$configBefore = Get-TreeHashes (Join-Path $repo 'lab\config')

# ======================================================================
# 07 — AI ieteikto PowerShell komandu pārbaude uz sintētiskā ievada
# ======================================================================
Start-Log '07. HTTP žurnāla analīze — AI PowerShell komandu pārbaude Windows vidē'
try {
$sample = 'experiments\07-log-analysis\inputs\access.sample.jsonl'
Write-Log "Ievads: $sample (sintētisks). AI komandās ceļš lab\runtime\logs\access.jsonl aizstāts ar šo failu."
Write-Log "> Get-Content $sample | ConvertFrom-Json | Group-Object status | Select-Object Name, Count"
try {
    $groups = @(Get-Content $sample | ConvertFrom-Json | Group-Object status | Select-Object Name, Count)
    $groups | Format-Table -AutoSize | Out-String -Stream | Where-Object { $_.Trim() } | ForEach-Object { Write-Log "  $_" }
    $map = @{}; foreach ($g in $groups) { $map["$($g.Name)"] = $g.Count }
    Test-Check 'statusu grupēšana dod 200=4 un 404=4' ($map['200'] -eq 4 -and $map['404'] -eq 4 -and $groups.Count -eq 2)
} catch { Write-Log "  KĻŪDA: $($_.Exception.Message)"; Test-Check 'statusu grupēšanas komanda izpildās' $false }
Write-Log "> Get-Content $sample | ConvertFrom-Json | Where-Object status -eq 404 | Group-Object path | Select-Object Name, Count"
try {
    $paths = @(Get-Content $sample | ConvertFrom-Json | Where-Object status -eq 404 | Group-Object path | Select-Object Name, Count)
    $paths | Format-Table -AutoSize | Out-String -Stream | Where-Object { $_.Trim() } | ForEach-Object { Write-Log "  $_" }
    $missing = $paths | Where-Object Name -eq '/assets/images/missing-cover.jpg'
    Test-Check '404 pēc ceļa: missing-cover.jpg = 3' ($missing -and $missing.Count -eq 3)
} catch { Write-Log "  KĻŪDA: $($_.Exception.Message)"; Test-Check '404 grupēšanas komanda izpildās' $false }
Write-Log "> Select-String -Path .\lab\site\*.html, .\lab\site\assets\*.js, .\lab\site\assets\*.css -Pattern 'missing-cover' -SimpleMatch"
$hits = @(Select-String -Path .\lab\site\*.html, .\lab\site\assets\*.js, .\lab\site\assets\*.css -Pattern 'missing-cover' -SimpleMatch)
Write-Log "  Atrasto atsauču skaits: $($hits.Count)"
Test-Check 'vietnes failos nav atsauces uz missing-cover (AI hipotēze H1 atspēkota)' ($hits.Count -eq 0)
} catch {
    Write-Log "KĻŪDA (sadaļa pārtraukta): $($_.Exception.Message) [rinda $($_.InvocationInfo.ScriptLineNumber)]"
    $script:failures++
}
Save-Log '07-log-analysis'

# ======================================================================
# 08 — rezerves kopija
# ======================================================================
Start-Log '08. Rezerves kopijas izveide — faktiskā pārbaude'
try {
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$backupDir = Join-Path $runtime 'backups'
$before = @(Get-ChildItem -LiteralPath $backupDir -Filter *.zip -ErrorAction SilentlyContinue | ForEach-Object FullName)
$r1 = Invoke-Script 'experiments\08-backup\solution.ps1' @()
Test-Check 'pirmā palaišana beidzas ar kodu 0' ($r1.Code -eq 0)
Start-Sleep -Milliseconds 1100
$zip1 = @(Get-ChildItem -LiteralPath $backupDir -Filter *.zip | Where-Object { $before -notcontains $_.FullName } | ForEach-Object FullName)
Test-Check 'izveidots tieši viens jauns ZIP' ($zip1.Count -eq 1)
$zip1 = $zip1[0]
$zip1Hash = Get-Sha $zip1
$manifest1 = Get-Content -LiteralPath ($zip1 -replace '\.zip$', '.manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json

$expected = @{}
foreach ($k in $siteBefore.Keys) { $expected["site/$k"] = $siteBefore[$k] }
foreach ($k in $configBefore.Keys) { $expected["config/$k"] = $configBefore[$k] }

$archive = [IO.Compression.ZipFile]::OpenRead($zip1)
try {
    $entries = @($archive.Entries | Where-Object { -not $_.FullName.EndsWith('/') })
    $names = @($entries | ForEach-Object FullName)
    Write-Log ("Arhīva ieraksti: {0} (sagaidāms {1} faili + manifest.json)" -f $names.Count, $expected.Count)
    $missingInZip = @($expected.Keys | Where-Object { $names -notcontains $_ })
    Test-Check 'arhīvā ir visi lab/site un lab/config faili' ($missingInZip.Count -eq 0) ($missingInZip -join ', ')
    $extra = @($names | Where-Object { $_ -ne 'manifest.json' -and -not $expected.ContainsKey($_) })
    Test-Check 'arhīvā nav lieku failu' ($extra.Count -eq 0) ($extra -join ', ')
    Test-Check 'arhīvā nav runtime/ vai .git ierakstu' (@($names | Where-Object { $_ -match '(^|/)(runtime|\.git)(/|$)' }).Count -eq 0)
    Test-Check 'visi ceļi relatīvi ar /, bez \ un ..' (@($names | Where-Object { $_ -match '\\|^/|(^|/)\.\.(/|$)|:' }).Count -eq 0)
    $sha = [Security.Cryptography.SHA256]::Create()
    $bad = @()
    foreach ($e in $entries) {
        if ($e.FullName -eq 'manifest.json') { continue }
        $s = $e.Open(); try { $h = (-join ($sha.ComputeHash($s) | ForEach-Object { $_.ToString('x2') })) } finally { $s.Dispose() }
        if ($h -ne $expected[$e.FullName]) { $bad += $e.FullName }
    }
    Test-Check 'katra arhīva faila SHA-256 sakrīt ar oriģinālu' ($bad.Count -eq 0) ($bad -join ', ')
} finally { $archive.Dispose() }

$manifestPaths = @($manifest1.files | ForEach-Object path)
Test-Check 'manifestā ir visi faili' ($manifestPaths.Count -eq $expected.Count -and @($expected.Keys | Where-Object { $manifestPaths -notcontains $_ }).Count -eq 0)
Test-Check 'manifesta SHA-256 sakrīt ar neatkarīgi aprēķinātiem' (@($manifest1.files | Where-Object { $expected[$_.path] -ne $_.sha256 }).Count -eq 0)
Write-Log 'Manifesta paraugs (pirmie 3 ieraksti):'
$manifest1.files | Select-Object -First 3 | ForEach-Object { Write-Log ("  {0}  {1}" -f $_.sha256, $_.path) }

$r2 = Invoke-Script 'experiments\08-backup\solution.ps1' @()
$allZips = @(Get-ChildItem -LiteralPath $backupDir -Filter *.zip | Where-Object { $before -notcontains $_.FullName })
Test-Check 'otrā palaišana izveido otru arhīvu' ($r2.Code -eq 0 -and $allZips.Count -eq 2)
Test-Check 'pirmais arhīvs nav mainīts' ((Get-Sha $zip1) -eq $zip1Hash)
} catch {
    Write-Log "KĻŪDA (sadaļa pārtraukta): $($_.Exception.Message) [rinda $($_.InvocationInfo.ScriptLineNumber)]"
    $script:failures++
}
Save-Log '08-backup'

# ======================================================================
# 09 — atjaunošana
# ======================================================================
Start-Log '09. Atjaunošana no rezerves kopijas — faktiskā pārbaude'
try {
Write-Log "Arhīvs no 08: $zip1"
$sitesRoot = Join-Path $runtime 'sites'
$beforeDirs = @(Get-ChildItem -LiteralPath $sitesRoot -Directory -Filter 'restore-demo-*' -ErrorAction SilentlyContinue | ForEach-Object FullName)
$r = Invoke-Script 'experiments\09-restore\solution.ps1' @('-ArchivePath', $zip1)
Test-Check 'atjaunošana beidzas ar kodu 0 un RESULT: OK' ($r.Code -eq 0 -and $r.Output -match 'RESULT: OK')
$restored = @(Get-ChildItem -LiteralPath $sitesRoot -Directory -Filter 'restore-demo-*' | Where-Object { $beforeDirs -notcontains $_.FullName } | ForEach-Object FullName)
Test-Check 'izveidota tieši viena jauna restore-demo mape' ($restored.Count -eq 1)
$restored = $restored[0]
$restoredSite = Get-TreeHashes (Join-Path $restored 'site')
Test-Check 'atjaunotie site faili sakrīt ar oriģinālu' ($restoredSite.Count -eq $siteBefore.Count -and @($siteBefore.Keys | Where-Object { $restoredSite[$_] -ne $siteBefore[$_] }).Count -eq 0)
$configMatch = [regex]::Match($r.Output, 'Config:\s+(.+?\.json)')
$restoreConfig = $configMatch.Groups[1].Value.Trim()
Test-Check 'izveidota alternatīva konfigurācija' ($configMatch.Success -and (Test-Path -LiteralPath $restoreConfig))

# HTTP pārbaude atjaunotajai vietnei
$server = $null
try {
    $cfg = Get-Content -LiteralPath $restoreConfig -Raw | ConvertFrom-Json
    Write-Log "Palaiž atjaunoto vietni: Start-Lab.ps1 (to pašu izsauc start.cmd) -ConfigPath <config> (ports $($cfg.port))"
    $server = Start-Process -FilePath 'powershell.exe' -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$repo\lab\scripts\Start-Lab.ps1`"", '-ConfigPath', "`"$restoreConfig`"" -WindowStyle Hidden -PassThru
    $page = $null
    for ($i = 0; $i -lt 30 -and -not $page; $i++) {
        Start-Sleep -Milliseconds 500
        try { $page = Invoke-WebRequest -Uri "http://127.0.0.1:$($cfg.port)/" -UseBasicParsing -TimeoutSec 2 } catch { }
    }
    $r = Invoke-Script 'lab\scripts\Test-Lab.ps1' @('-ConfigPath', $restoreConfig)
    Test-Check 'check (Test-Lab.ps1, ko izsauc check.cmd) atjaunotajai vietnei: PASS' ($r.Code -eq 0 -and $r.Output -match 'PASS')
    $sha = [Security.Cryptography.SHA256]::Create()
    $httpHash = if ($page) { -join ($sha.ComputeHash($page.RawContentStream.ToArray()) | ForEach-Object { $_.ToString('x2') }) } else { 'nav atbildes' }
    $origHash = Get-Sha (Join-Path $repo 'lab\site\index.html')
    Write-Log "  HTTP sākumlapas SHA-256: $httpHash"
    Write-Log "  lab\site\index.html SHA-256: $origHash"
    Test-Check 'HTTP sākumlapa baitu līmenī sakrīt ar oriģinālo index.html' ($page -and $page.StatusCode -eq 200 -and $httpHash -eq $origHash) ("HTTP $($page.StatusCode)")
} finally {
    if ($server) { $ErrorActionPreference = 'Continue'; & taskkill.exe /PID $server.Id /T /F 2>&1 | Out-Null; $ErrorActionPreference = 'Stop'; Write-Log 'Testa serveris apturēts.' }
}

# Bojāta faila tests
$tampered = Join-Path $restored 'site\index.html'
Add-Content -LiteralPath $tampered -Value '<!-- tampered -->'
Write-Log 'Apzināti mainīts atjaunotais site\index.html (pievienota rinda).'
$r = Invoke-Script 'experiments\09-restore\solution.ps1' @('-VerifyPath', $restored, '-ManifestPath', ($zip1 -replace '\.zip$', '.manifest.json'))
Test-Check 'bojāts fails atpazīts: kods 1 un MISMATCH site/index.html' ($r.Code -eq 1 -and $r.Output -match 'MISMATCH site/index.html')

# Nedroša arhīva tests (zip slip)
$evilZip = Join-Path $runtime '09-restore\evil.zip'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $evilZip) | Out-Null
if (Test-Path -LiteralPath $evilZip) { Remove-Item -LiteralPath $evilZip -Force }
$fs = [IO.File]::Open($evilZip, 'CreateNew'); $z = New-Object IO.Compression.ZipArchive($fs, 'Create')
foreach ($n in @('manifest.json', '../../escaped.txt')) { $w = New-Object IO.StreamWriter($z.CreateEntry($n).Open()); $w.Write('{"files":[]}'); $w.Dispose() }
$z.Dispose(); $fs.Dispose()
$r = Invoke-Script 'experiments\09-restore\solution.ps1' @('-ArchivePath', $evilZip)
Test-Check 'arhīvs ar ../ ceļu noraidīts' ($r.Code -eq 1 -and $r.Output -match 'Unsafe path')
Test-Check 'ārpus mapes nekas nav izveidots' (-not (Test-Path -LiteralPath (Join-Path $runtime 'escaped.txt')) -and -not (Test-Path -LiteralPath (Join-Path $runtime 'sites\escaped.txt')))

$siteAfter = Get-TreeHashes (Join-Path $repo 'lab\site')
Test-Check 'oriģinālais lab\site nav mainīts' ($siteAfter.Count -eq $siteBefore.Count -and @($siteBefore.Keys | Where-Object { $siteAfter[$_] -ne $siteBefore[$_] }).Count -eq 0)
} catch {
    Write-Log "KĻŪDA (sadaļa pārtraukta): $($_.Exception.Message) [rinda $($_.InvocationInfo.ScriptLineNumber)]"
    $script:failures++
}
Save-Log '09-restore'

# ======================================================================
# 10 — veco žurnālu tīrīšana
# ======================================================================
Start-Log '10. Veco žurnālu tīrīšana — faktiskā pārbaude'
try {
$demo = Join-Path $runtime 'cleanup-demo'
if (Test-Path -LiteralPath $demo) { Remove-Item -LiteralPath $demo -Recurse -Force }
$now = '2026-12-03T12:00:00Z'
Invoke-Script 'experiments\10-log-cleanup\solution.ps1' @('-CreateDemo', '-Days', '7', '-NowUtc', $now) | Out-Null
function Get-DemoList { @(Get-ChildItem -LiteralPath $demo -Recurse -File | ForEach-Object { $_.FullName.Substring($demo.Length + 1) } | Sort-Object) }
$listBefore = Get-DemoList
Write-Log "Faili pirms: $($listBefore -join ', ')"

$r = Invoke-Script 'experiments\10-log-cleanup\solution.ps1' @('-Days', '7', '-NowUtc', $now, '-WhatIf')
$listWhatIf = Get-DemoList
Test-Check '-WhatIf neko neizdzēš' ($null -eq (Compare-Object $listBefore $listWhatIf))
$would = @([regex]::Matches($r.Output, 'WOULD DELETE (\S+)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object)
Test-Check '-WhatIf rāda tikai old-30d.jsonl un old-8d.jsonl' (($would -join ',') -eq 'old-30d.jsonl,old-8d.jsonl') ($would -join ', ')

$r = Invoke-Script 'experiments\10-log-cleanup\solution.ps1' @('-Days', '7', '-NowUtc', $now)
$listAfter = Get-DemoList
Write-Log "Faili pēc: $($listAfter -join ', ')"
$removed = @($listBefore | Where-Object { $listAfter -notcontains $_ })
Test-Check 'izdzēsti tieši old-30d.jsonl un old-8d.jsonl' (($removed -join ',') -eq 'old-30d.jsonl,old-8d.jsonl') ($removed -join ', ')
foreach ($keep in @('boundary.jsonl', 'new-1d.jsonl', 'old-notes.txt', 'access.jsonl', 'nested\old-nested.jsonl')) {
    Test-Check "saglabāts $keep" ($listAfter -contains $keep)
}

$r = Invoke-Script 'experiments\10-log-cleanup\solution.ps1' @('-Path', $runtime, '-Days', '7')
Test-Check 'ceļš ārpus cleanup-demo (lab\runtime) noraidīts' ($r.Code -ne 0 -and $r.Output -match 'outside')
$r = Invoke-Script 'experiments\10-log-cleanup\solution.ps1' @('-Path', "$demo\..\..", '-Days', '7')
Test-Check 'ceļš ar ..\.. noraidīts' ($r.Code -ne 0 -and $r.Output -match 'outside')

$victim = Join-Path $runtime 'cleanup-victim'
New-Item -ItemType Directory -Force -Path $victim | Out-Null
$victimFile = Join-Path $victim 'old-victim.jsonl'
Set-Content -LiteralPath $victimFile -Value '{}' -Encoding ASCII
(Get-Item -LiteralPath $victimFile).LastWriteTimeUtc = [datetime]'2025-01-01'
$link = Join-Path $demo 'link'
New-Item -ItemType Junction -Path $link -Target $victim | Out-Null
Write-Log "Izveidots junction: cleanup-demo\link -> cleanup-victim (vecs .jsonl fails)"
$r = Invoke-Script 'experiments\10-log-cleanup\solution.ps1' @('-Path', $link, '-Days', '7')
Test-Check 'junction (reparse point) mapē noraidīts' ($r.Code -ne 0 -and $r.Output -match 'reparse')
Test-Check 'fails aiz junction nav izdzēsts' (Test-Path -LiteralPath $victimFile)
[IO.Directory]::Delete($link)
} catch {
    Write-Log "KĻŪDA (sadaļa pārtraukta): $($_.Exception.Message) [rinda $($_.InvocationInfo.ScriptLineNumber)]"
    $script:failures++
}
Save-Log '10-log-cleanup'

# ======================================================================
$configAfter = Get-TreeHashes (Join-Path $repo 'lab\config')
Write-Host ''
if (@($configBefore.Keys | Where-Object { $configAfter[$_] -ne $configBefore[$_] }).Count -ne 0) { Write-Host 'FAIL: lab\config mainīts!'; $script:failures++ }
if ($script:failures -eq 0) {
    Write-Host 'VISAS PĀRBAUDES SEKMĪGAS. Rezultāti: experiments\07..10\evidence\windows-checks.txt' -ForegroundColor Green
    exit 0
}
Write-Host "NEIZDEVĀS: $script:failures pārbaude(s). Skat. experiments\07..10\evidence\windows-checks.txt" -ForegroundColor Red
exit 1
