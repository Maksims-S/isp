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
