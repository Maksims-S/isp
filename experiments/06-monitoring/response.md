# AI atbilde

- AI rīks: OpenAI Codex CLI ("codex exec").
- Modelis: "gpt-6.2-sol".
- Izpildes datums: 01.12.2026.
- Sesija: atsevišķa tikai teksta sesija lasīšanas režīmā. Risinājums pārbaudīts pēc atbildes saglabāšanas.

## Sākotnējā atbilde

Saglabā šo skriptu kā `experiments/06-monitoring/solution.ps1`. Katrā ciklā tas pārbauda abus URL un ieraksta vienu rezultātu ar UTC laiku, cikla numuru un `PASS` vai `FAIL`. Pēc atsevišķas HTTP kļūmes skripts turpina uzraudzību. CSV fails pēc noklusējuma ir `lab/runtime/monitoring.csv`. Ja izvēlētais fails jau pastāv, pirmā cikla ieraksts to pārraksta.

```powershell
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$ConfigPath = 'lab/config/server.json',

    [ValidateRange(1, 2147483647)]
    [int]$Count = 10,

    [ValidateRange(1, 2147483647)]
    [int]$IntervalSeconds = 2,

    [ValidateRange(1, 2147483)]
    [int]$TimeoutSeconds = 5,

    [ValidateNotNullOrEmpty()]
    [string]$CsvPath = 'monitoring.csv'
)

$ErrorActionPreference = 'Stop'

function Test-Endpoint {
    param(
        [System.Net.Http.HttpClient]$Client,
        [uri]$Uri,
        [switch]$Health
    )

    $response = $null
    try {
        $response = $Client.GetAsync($Uri).GetAwaiter().GetResult()
        if ($response.StatusCode -ne [System.Net.HttpStatusCode]::OK) {
            return $false
        }

        $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        if ($Health) {
            if ($body.TrimStart() -notmatch '^\{') {
                return $false
            }

            $marker = ConvertFrom-Json -InputObject $body
            return ($marker.service -is [string] -and $marker.service -ceq 'isp-lab')
        }

        return ($body.IndexOf('LAN Party', [StringComparison]::Ordinal) -ge 0)
    }
    catch {
        Write-Verbose ('{0} — {1}' -f $Uri, $_.Exception.Message)
        return $false
    }
    finally {
        if ($null -ne $response) {
            $response.Dispose()
        }
    }
}

$handler = $null
$client = $null
$exitCode = 0

try {
    Add-Type -AssemblyName System.Net.Http

    $repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
    if (-not [IO.Path]::IsPathRooted($ConfigPath)) {
        $ConfigPath = Join-Path $repoRoot $ConfigPath
    }

    $config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
    if ($config.host -isnot [string] -or $config.host -cne '127.0.0.1') {
        throw 'Konfigurācijā host jābūt 127.0.0.1.'
    }
    if (($config.port -isnot [int] -and $config.port -isnot [long]) -or
        $config.port -lt 1024 -or $config.port -gt 65535) {
        throw 'Konfigurācijā port jābūt veselam skaitlim no 1024 līdz 65535.'
    }

    $runtime = [IO.Path]::GetFullPath((Join-Path $repoRoot 'lab/runtime'))
    if (-not [IO.Path]::IsPathRooted($CsvPath)) {
        $CsvPath = Join-Path $runtime $CsvPath
    }

    $csvFile = [IO.Path]::GetFullPath($CsvPath)
    $runtimePrefix = $runtime + [IO.Path]::DirectorySeparatorChar
    if (-not $csvFile.StartsWith($runtimePrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'CSV failam jāatrodas mapē lab/runtime.'
    }

    $relativeCsv = $csvFile.Substring($runtimePrefix.Length)
    foreach ($part in ($relativeCsv -split '[\\/]')) {
        if ($part -match '[:*?"<>|]' -or $part -match '[. ]$' -or
            $part -match '^(CON|PRN|AUX|NUL|COM[1-9¹²³]|LPT[1-9¹²³])(\.|$)') {
            throw 'CSV ceļā ir nederīgs Windows faila vai mapes nosaukums.'
        }
    }

    for ($path = $csvFile; $path -ne $repoRoot; $path = [IO.Path]::GetDirectoryName($path)) {
        $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
        if ($null -ne $item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "CSV ceļā nav atļauta novirzīšana uz citu ceļu ($path)."
        }
    }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($csvFile))

    $handler = [System.Net.Http.HttpClientHandler]::new()
    $handler.UseProxy = $false
    $handler.AllowAutoRedirect = $false
    $client = [System.Net.Http.HttpClient]::new($handler)
    $client.Timeout = [TimeSpan]::FromSeconds($TimeoutSeconds)

    $homeUri = [uri]('http://127.0.0.1:{0}/' -f $config.port)
    $healthUri = [uri]::new($homeUri, 'health.json')

    for ([long]$cycle = 1; $cycle -le $Count; $cycle++) {
        $homeOk = Test-Endpoint -Client $client -Uri $homeUri
        $healthOk = Test-Endpoint -Client $client -Uri $healthUri -Health

        $status = 'PASS'
        if (-not ($homeOk -and $healthOk)) {
            $status = 'FAIL'
            $exitCode = 1
        }

        $row = [pscustomobject][ordered]@{
            UtcTime = [DateTime]::UtcNow.ToString('o', [Globalization.CultureInfo]::InvariantCulture)
            Cycle   = $cycle
            Status  = $status
        }

        $row | Export-Csv -LiteralPath $csvFile -NoTypeInformation -Encoding UTF8 -Append:($cycle -gt 1)
        Write-Host ('{0} {1} {2}' -f $row.UtcTime, $row.Cycle, $row.Status)

        if ($cycle -lt $Count) {
            Start-Sleep -Seconds $IntervalSeconds
        }
    }
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    $exitCode = 1
}
finally {
    if ($null -ne $client) {
        $client.Dispose()
    }
    elseif ($null -ne $handler) {
        $handler.Dispose()
    }
}

exit $exitCode
```

Laiks tiek fiksēts pēc abiem pieprasījumiem. Relatīvs `ConfigPath` tiek interpretēts no repozitorija saknes, savukārt relatīvs `CsvPath` tiek interpretēts no `lab/runtime`. Var norādīt arī absolūtu CSV ceļu šajā mapē. Lauku `site_root` izmanto serveris. Uzraudzības skripts pārbauda servera HTTP atbildes, un `/health.json` apliecina statiskā marķiera pieejamību.

### Sekmīga pārbaude un servera apturēšana

Abus PowerShell termināļus atver repozitorija saknē.

1. Pirmajā terminālī palaid testa serveri un atstāj to darboties.

   ```powershell
   .\start.cmd -ConfigPath .\lab\config\server.json
   ```

2. Otrajā terminālī palaid vienreizējo pārbaudi un pēc tam trīs uzraudzības ciklus.

   ```powershell
   .\check.cmd -ConfigPath .\lab\config\server.json

   powershell.exe -NoProfile -File .\experiments\06-monitoring\solution.ps1 `
       -ConfigPath .\lab\config\server.json -Count 3 -IntervalSeconds 2 `
       -TimeoutSeconds 3 -CsvPath baseline.csv
   $code = $LASTEXITCODE
   Import-Csv .\lab\runtime\baseline.csv | Format-Table -AutoSize
   "Izejas kods $code"
   ```

   Sagaidāmas trīs `PASS` rindas un izejas kods `0`.

3. Otrajā terminālī sāc ilgāku uzraudzību.

   ```powershell
   powershell.exe -NoProfile -File .\experiments\06-monitoring\solution.ps1 `
       -Count 8 -IntervalSeconds 4 -TimeoutSeconds 3 -CsvPath interrupted.csv
   $code = $LASTEXITCODE
   Import-Csv .\lab\runtime\interrupted.csv | Format-Table -AutoSize
   "Izejas kods $code"
   ```

   Kad otrajā terminālī parādās pirmais `PASS`, nospied **Ctrl+C pirmajā terminālī**, kur darbojas serveris. Ļauj uzraudzībai pabeigt visus astoņus ciklus. CSV failā jābūt astoņām rindām, tostarp `PASS` pirms apturēšanas un `FAIL` pēc tās. Sagaidāmais izejas kods ir `1`.

### Pārbaude ar nepareizu `health.json` marķieri

Kad sākotnējais serveris ir apturēts, pirmajā terminālī izveido atsevišķu testa vietni un konfigurāciju zem `lab/runtime`. Testa konfigurācija izmanto sākotnējo adresi un portu, tāpēc pārbaudei var izmantot to pašu servera palaišanas komandu ar citu `ConfigPath`.

```powershell
$fixture = Join-Path (Resolve-Path .\lab\runtime).Path `
    ('bad-marker-' + [guid]::NewGuid().ToString('N'))
$site = Join-Path $fixture 'site'
New-Item -ItemType Directory -Path $site -Force | Out-Null

Set-Content -LiteralPath (Join-Path $site 'index.html') `
    -Value '<!doctype html><title>LAN Party</title><h1>LAN Party</h1>' -Encoding Ascii
Set-Content -LiteralPath (Join-Path $site 'health.json') `
    -Value '{"service":"wrong-service","type":"static-content-marker"}' -Encoding Ascii

$testConfig = Get-Content -LiteralPath .\lab\config\server.json -Raw | ConvertFrom-Json
$testConfig.site_root = $site
$testConfigPath = Join-Path $fixture 'server.json'
$testConfig | ConvertTo-Json | Set-Content -LiteralPath $testConfigPath -Encoding Ascii
$testConfigPath
.\start.cmd -ConfigPath $testConfigPath
```

Kad serveris ir palaists, otrajā terminālī izpildi šo bloku. Kad tiek prasīts testa konfigurācijas ceļš, ielīmē pirmajā terminālī izdrukāto ceļu.

```powershell
$testConfigPath = Read-Host 'Testa server.json pilnais ceļš'
$testConfig = Get-Content -LiteralPath $testConfigPath -Raw | ConvertFrom-Json
$baseUrl = 'http://127.0.0.1:{0}' -f $testConfig.port

$home = Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/" -TimeoutSec 3
$health = Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/health.json" -TimeoutSec 3
"HTTP $($home.StatusCode), LAN Party atrasts $($home.Content.Contains('LAN Party'))"
"HTTP $($health.StatusCode), marķieris $(($health.Content | ConvertFrom-Json).service)"

powershell.exe -NoProfile -File .\experiments\06-monitoring\solution.ps1 `
    -ConfigPath $testConfigPath -Count 2 -IntervalSeconds 1 `
    -TimeoutSeconds 3 -CsvPath bad-marker.csv
$code = $LASTEXITCODE
Import-Csv .\lab\runtime\bad-marker.csv | Format-Table -AutoSize
"Izejas kods $code"
```

Abiem URL jāatgriež HTTP `200`, sākumlapā jābūt `LAN Party`, un marķierim jābūt `wrong-service`. Sagaidāmas divas `FAIL` rindas un izejas kods `1`. Pēc pārbaudes apturi testa serveri ar **Ctrl+C** pirmajā terminālī. Testa vietne, konfigurācija un CSV faili atrodas zem `lab/runtime`.

## Pārbaudes piezīmes

- [solution.ps1](solution.ps1) saglabā AI skripta tekstu bez loģikas izmaiņām. UTF-8 BOM ļauj Windows PowerShell 5.1 nolasīt latviešu tekstu.
- AI ieteiktā testa vietne zem `lab/runtime/bad-marker-…/site` izraisīja `site_root must be inside lab/site or lab/runtime/sites` un kodu `1`. Testa vietni pārvietoja uz atļauto `lab/runtime/sites/` apakšmapi.
- Pamatstends darbojās uz 8080, tāpēc pārbaudēm izmantoja atsevišķas konfigurācijas un portus. Faktiskajā pārbaudē Ctrl+C notikumu nosūtīja tikai eksperimenta servera konsolei. [Komandu izvade](evidence/verification.txt)

## Labotā testa vietnes sagatavošana

No repozitorija saknes izveido sintētisku vietni zem atļautās saknes un palaid to uz brīva 18083 porta. Skripts sagatavo vietni tikai tad, ja abi testa mērķi vēl nepastāv.

```powershell
$site = '.\lab\runtime\sites\monitor-06-bad-marker'
$config = '.\lab\runtime\06-monitoring\bad-marker.json'
$siteExists = Test-Path -LiteralPath $site
$configExists = Test-Path -LiteralPath $config
if ($siteExists -xor $configExists) {
    throw 'Testa vietnei un konfigurācijai jābūt sagatavotām kopā.'
}
if (-not $siteExists) {
    New-Item -ItemType Directory -Force -Path $site | Out-Null
    New-Item -ItemType Directory -Force -Path .\lab\runtime\06-monitoring | Out-Null
    Set-Content -LiteralPath (Join-Path $site 'index.html') -Value '<!doctype html><title>LAN Party</title><h1>LAN Party</h1>' -Encoding Ascii
    Set-Content -LiteralPath (Join-Path $site 'health.json') -Value '{"service":"wrong-service","type":"static-content-marker"}' -Encoding Ascii
    @{ host = '127.0.0.1'; port = 18083; site_root = 'runtime/sites/monitor-06-bad-marker' } |
        ConvertTo-Json | Set-Content -LiteralPath $config -Encoding UTF8
}
.\start.cmd -ConfigPath $config
```

Otrajā terminālī pārbaudi marķieri un pēc tam palaid uzraudzību. Sagaidāms HTTP 200, `wrong-service`, divas `FAIL` rindas un izejas kods `1`.

```powershell
$response = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:18083/health.json' -TimeoutSec 3
$response.StatusCode
($response.Content | ConvertFrom-Json).service
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\experiments\06-monitoring\solution.ps1 -ConfigPath .\lab\runtime\06-monitoring\bad-marker.json -Count 2 -IntervalSeconds 1 -TimeoutSeconds 2 -CsvPath '06-monitoring/bad-marker.csv'
$LASTEXITCODE
Import-Csv -LiteralPath .\lab\runtime\06-monitoring\bad-marker.csv
```
