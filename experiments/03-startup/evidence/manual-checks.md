# Manuālā Ctrl+C pārbaude — veikta

Pārbaudes datums: **01.12.2026**. Lietotājs palaida laboto `solution.ps1` savā PowerShell logā ar lokālo konfigurāciju portam **18303**, atvēra vietni, apturēja serveri un nosūtīja termināļa izvadi. Codex pēc tam atsevišķi pārbaudīja, ka HTTP savienojums ar šo portu vairs neizdodas.

Pierādījums: [manual-console.txt](manual-console.txt) — lietotāja iesniegtās termināļa izvades būtiskais fragments un atsevišķās pieejamības pārbaudes rezultāts. Nav pievienots manuālās pārbaudes ekrānuzņēmums; pamats ir lietotāja iesniegtais teksta izraksts.

| Pārbaude | Faktiskais rezultāts |
| --- | --- |
| Vai pareizais skripts palaists? | Jā — komandā experiments/03-startup/solution.ps1, konfigurācija live.json, ports 18303 |
| HTTP statuss pirms apturēšanas | GET / 200; lietotājs apstiprināja, ka vietne atvērās |
| Vai serveris pēc Ctrl+C apstājās? | Izvadīts Server stopped. un atgriezās PowerShell uzaicinājums |
| Skripta iziešanas kods | $LASTEXITCODE = 0 |
| HTTP pieejamība pēc apturēšanas | Codex pieprasījums neizdevās: Unable to connect to the remote server |

Iepriekš lietotāja izvadē redzamais `start.cmd` uz 8080 ir cits palaidējs. Šī eksperimenta secinājumu pamato tikai turpmākā `solution.ps1` palaišana uz 18303.

## Palaišana kopijā ar atstarpēm

Jau pārbaudīta ar īsto serveri un vietnes kopiju: HTTP 200, LAN Party un health marķieris portā 18304. Skatīt `spaced-checkout-http.txt`.

## Gala vērtējums

Pēc dokumentētā parametra nosaukuma labojuma pieņemšanas kritēriji ir izpildīti. Eksperiments **veikts; risinājums pieņemts pēc labojuma**. Pieņemts labotais `solution.ps1`; sākotnējais AI variants nedarbojās ar pirmo mēģinājumu un nav pieņemts lietošanai bez labojuma.

## Kā atkārtot manuālo pārbaudi pēc klonēšanas

Pārbaudes konfigurācija ir ģenerēts lokāls fails. Pirms pirmās atkārtošanas no repozitorija saknes to izveido pats:

```powershell
New-Item -ItemType Directory -Force .\lab\runtime\03-startup | Out-Null
'{"host":"127.0.0.1","port":18303,"site_root":"site"}' | Set-Content .\lab\runtime\03-startup\live.json -Encoding UTF8
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\experiments\03-startup\solution.ps1 -ConfigPath .\lab\runtime\03-startup\live.json
```

Ja Python nav automātiski atrasts, pievieno `-PythonPath "C:\faktiskais\ceļš\python.exe"`. Atver vietni uz 18303, apturi ar Ctrl+C un pēc atgriešanās terminālī izpildi `$LASTEXITCODE`; sagaidāms 0. Pēc tam HTTP pieprasījumam vairs nav jāizdodas. Katrs dalībnieks izvēlas brīvu portu savā datorā.
