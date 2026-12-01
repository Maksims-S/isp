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
