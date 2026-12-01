# AI atbilde

- AI rīks: OpenAI Codex CLI ("codex exec").
- Modelis: "gpt-6.2-sol".
- Izpildes datums: 01.12.2026.
- Sesija: atsevišķa tikai teksta sesija lasīšanas režīmā. Risinājums pārbaudīts pēc atbildes saglabāšanas.

## Sākotnējā atbilde

Izpildi šo bloku Windows PowerShell 5.1 no repozitorija saknes. Tas pieņem, ka sākumlapas fails ir `lab/site/index.html`. Ja kāds no trim testa mērķiem jau pastāv, bloks apstājas pirms kopēšanas vai rakstīšanas.

```powershell
$lab = (Resolve-Path -LiteralPath '.\lab' -ErrorAction Stop).Path
$sourceSite = Join-Path $lab 'site'
$sourceIndex = Join-Path $sourceSite 'index.html'
$runtime = Join-Path $lab 'runtime'
$sites = Join-Path $runtime 'sites'
$demoSite = Join-Path $sites 'config-demo'
$validConfig = Join-Path $runtime 'config-demo.json'
$invalidConfig = Join-Path $runtime 'config-demo-invalid.json'

foreach ($target in @($demoSite, $validConfig, $invalidConfig)) {
    if (Test-Path -LiteralPath $target -ErrorAction Stop) {
        throw "Testa mērķis jau pastāv: $target"
    }
}

$originalIndexHash = (Get-FileHash -LiteralPath $sourceIndex -Algorithm SHA256 -ErrorAction Stop).Hash
$indexBytes = [System.IO.File]::ReadAllBytes($sourceIndex)
$hasBom = $indexBytes.Length -ge 3 -and
    $indexBytes[0] -eq 0xEF -and $indexBytes[1] -eq 0xBB -and $indexBytes[2] -eq 0xBF
$indexEncoding = [System.Text.UTF8Encoding]::new($hasBom, $true)
$html = [System.IO.File]::ReadAllText($sourceIndex, $indexEncoding)
$heading = '<h1 id="saturs" tabindex="-1">Tavs vakars.<br>Tavi spēles noteikumi.</h1>'
$marker = 'ISP CONFIG DEMO 04'

if (-not $html.Contains($heading) -or $html.Contains($marker)) {
    throw 'Sākumlapā trūkst gaidītā virsraksta vai marķieris jau ir ievietots.'
}

[System.IO.Directory]::CreateDirectory($sites) | Out-Null
Copy-Item -LiteralPath $sourceSite -Destination $demoSite -Recurse -ErrorAction Stop
$demoIndex = Join-Path $demoSite 'index.html'
$demoHtml = $html.Replace($heading, "$heading<p><strong>$marker</strong></p>")
[System.IO.File]::WriteAllText($demoIndex, $demoHtml, $indexEncoding)

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$validJson = '{"host":"127.0.0.1","port":8081,"site_root":"runtime/sites/config-demo"}'
$invalidJson = '{"host":"127.0.0.1","port":80,"site_root":"runtime/sites/config-demo"}'
[System.IO.File]::WriteAllText($validConfig, $validJson, $utf8NoBom)
[System.IO.File]::WriteAllText($invalidConfig, $invalidJson, $utf8NoBom)
```

Marķieri ievieto uzreiz aiz kopijas virsraksta. Kopijas `health.json` saglabā oriģinālo saturu ar `service` vērtību `isp-lab`.

**Servera palaišana**

Atsevišķā PowerShell logā no repozitorija saknes palaid serveri un atstāj to darboties HTTP pārbaudes laikā.

```powershell
.\lab\start.cmd -ConfigPath (Resolve-Path -LiteralPath '.\lab\runtime\config-demo.json').Path
```

**Pārbaude ar `check.cmd`**

Ja `check.cmd` pieņem to pašu `-ConfigPath` parametru kā `start.cmd`, izpildi šo komandu no repozitorija saknes. Uzdevumā norādīts tikai `start.cmd` parametra nosaukums, tāpēc `check.cmd` izsaukums ir balstīts uz šo pieņēmumu.

```powershell
.\lab\check.cmd -ConfigPath (Resolve-Path -LiteralPath '.\lab\runtime\config-demo.json').Path
```

**HTTP statusa, marķiera un oriģināla pārbaude**

Izpildi tajā pašā PowerShell sesijā, kurā palaidi sagatavošanas bloku, lai būtu pieejama pirms kopēšanas aprēķinātā SHA-256 kontrolsumma.

```powershell
$response = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8081/' -ErrorAction Stop
if ($response.StatusCode -ne 200 -or -not $response.Content.Contains('ISP CONFIG DEMO 04')) {
    throw 'Kopijas sākumlapai jāatgriež HTTP 200 un jāsatur marķieris.'
}
"HTTP $($response.StatusCode) | atrasts ISP CONFIG DEMO 04"

$currentIndexHash = (Get-FileHash -LiteralPath '.\lab\site\index.html' -Algorithm SHA256 -ErrorAction Stop).Hash
if ($currentIndexHash -ne $originalIndexHash) {
    throw 'Oriģinālās sākumlapas SHA-256 kontrolsumma ir mainījusies.'
}
'Oriģinālās sākumlapas SHA-256 kontrolsumma sakrīt.'
```

**Nederīgā porta pārbaude**

No repozitorija saknes palaid `start.cmd` ar negatīvās pārbaudes konfigurāciju. Saglabā `$LASTEXITCODE` uzreiz pēc izsaukuma. Sagaidāma porta validācijas kļūda un izejas kods, kas atšķiras no nulles.

```powershell
.\lab\start.cmd -ConfigPath (Resolve-Path -LiteralPath '.\lab\runtime\config-demo-invalid.json').Path
$invalidExitCode = $LASTEXITCODE
if ($invalidExitCode -eq 0) {
    throw 'Konfigurācijai ar portu 80 bija jāizraisa starta kļūda.'
}
"Nederīgās konfigurācijas izejas kods: $invalidExitCode"
```

## Pārbaudē veiktie labojumi

- Sagatavošanas bloks saglabāts [solution.ps1](solution.ps1) bez loģikas izmaiņām. Skripts saglabāts UTF-8 ar BOM, lai Windows PowerShell 5.1 nolasītu latviešu tekstu.
- Sākotnējie `.\lab\start.cmd` un `.\lab\check.cmd` izsaukumi izraisīja `CommandNotFoundException`. Abas komandas atrodas repozitorija saknē un pieņem `-ConfigPath`. Ar pareizajiem ceļiem pārbaudīja gan darbojošos kopiju, gan nederīgo portu.
- AI ieteica salīdzināt sākumlapas SHA-256. Pārbaudē salīdzināja arī pamata konfigurācijas un visu oriģinālās vietnes failu SHA-256. [Komandu izvade](evidence/verification.txt)
