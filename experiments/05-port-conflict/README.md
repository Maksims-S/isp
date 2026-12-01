# 05. Aizņemta porta diagnostika

**Statuss:** veikts. AI diagnoze un risinājums apstiprināti praktiskā pārbaudē.

**Izpilde:** uzdevums veikts ar Codex pēc lietotāja pieprasījuma. Grupas dalībnieka vārds jānorāda kopējā ieguldījumu uzskaitē.

## Mērķis

Pārbaudīt, vai AI pēc faktiskās palaišanas kļūdas nosaka porta konfliktu un piedāvā drošu veidu, kā palaist otru LAN Party instanci.

## Priekšnosacījumi

Windows PowerShell 5.1, Python 3.10+ un divi brīvi testa porti. Izmēģinājumam izvēlēti 18080 un 18081, jo pamata vietne jau darbojās uz 8080. Abas instances izmanto vienu servera kodu un vietnes saturu, katra darbojas atsevišķā Python procesā.

## Kā atkārtot pārbaudi

1. No repozitorija saknes pārbaudi, vai testa portiem nav klausītāju. Ja abi brīvi, sagatavo konfigurācijas, kuras vēl nepastāv.

   ```powershell
   netstat.exe -ano -p tcp | Select-String ':(18080|18081)\s+\S+\s+LISTENING'
   New-Item -ItemType Directory -Force -Path .\lab\runtime\05-port-conflict | Out-Null

   foreach ($case in @{ occupied = 18080; alternate = 18081 }.GetEnumerator()) {
       $config = ".\lab\runtime\05-port-conflict\$($case.Key).json"
       if (-not (Test-Path -LiteralPath $config)) {
           @{ host = '127.0.0.1'; port = $case.Value; site_root = 'site' } |
               ConvertTo-Json | Set-Content -LiteralPath $config -Encoding UTF8
       }
   }
   ```

2. Pirmajā terminālī palaid `start.cmd` ar konfigurāciju `occupied.json` un atstāj serveri darboties.

   ```powershell
   .\start.cmd -ConfigPath .\lab\runtime\05-port-conflict\occupied.json
   ```

3. Otrā terminālī izpildi to pašu palaišanas komandu un uzreiz pārbaudi `$LASTEXITCODE`. Sagaidāms `WinError 10048` un kods `1`. Pēc tam nosaki klausītāju.

   ```powershell
   $listeners = Get-NetTCPConnection -State Listen -LocalPort 18080
   $listeners | Select-Object LocalAddress, LocalPort, OwningProcess
   $listeners.OwningProcess | Sort-Object -Unique | ForEach-Object {
       Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = $_" |
           Select-Object ProcessId, Name, ExecutablePath, CommandLine
   }
   ```

   Ja `Get-NetTCPConnection` nav pieejama, izmanto `netstat.exe -ano -p tcp` un atrodi `LISTENING` rindu portam 18080. PID redzams pēdējā kolonnā.

4. Otrajā terminālī palaid alternatīvo instanci. Kamēr darbojas abas, trešajā terminālī pārbaudi katru ar attiecīgo konfigurāciju. Sagaidāms `PASS` abām. Pēc pārbaudes apturi savas instances ar Ctrl+C to termināļos.

   ```powershell
   .\start.cmd -ConfigPath .\lab\runtime\05-port-conflict\alternate.json
   ```

   ```powershell
   .\check.cmd -ConfigPath .\lab\runtime\05-port-conflict\occupied.json
   .\check.cmd -ConfigPath .\lab\runtime\05-port-conflict\alternate.json
   ```

## Pieņemšanas kritēriji

- [x] Otrā servera instance ar to pašu adresi `127.0.0.1:18080` atgrieza `WinError 10048` un izejas kodu `1`.
- [x] `Get-NetTCPConnection` un `netstat` uzrādīja PID `28632`. To salīdzināja ar pirmās instances PID un palaišanas laiku. Procesa komandrinda norādīja uz `lab/server.py` un izmantoto konfigurāciju.
- [x] Uz 18081 palaistā otrā instance izturēja `check.cmd` pārbaudi. Abas instances vienlaikus atbildēja ar HTTP 200. Pēc pārbaudes apturēja tikai abas eksperimenta instances.

## Pierādījumi

- [prompt.md](prompt.md) — atsevišķā Codex CLI sesijā nosūtītā uzvedne ar faktisko kļūdas tekstu un izmantoto konfigurāciju.
- [response.md](response.md) — pilna sākotnējā atbilde un pārbaudes piezīmes.
- [evidence/verification.txt](evidence/verification.txt) — faktiskā palaišanas kļūda, abu diagnostikas rīku izvade, divu klausītāju PID un HTTP rezultāti.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | `a9c18e185e04e76a1c73794718d666f52581b45b`, Windows PowerShell 5.1.19041.6456, Python 3.14.10 |
| AI rīks, modelis, izpildes datums | OpenAI Codex CLI, `gpt-6.2-sol`, 01.12.2026 |
| Pirmās atbildes rezultāts | Porta konflikta diagnoze apstiprināta. Piedāvātā konfigurācija un palaišanas komandas darbojās bez labojumiem. |
| Pārbaudes precizējums | Brīvam portam `Get-NetTCPConnection` atgrieza `CmdletizationQuery_NotFound`. `netstat` un faktiskā palaišana apstiprināja, ka ports 18081 bija pieejams. |
| Darbības pēc pārbaudes | Apturēja abus testa procesus. Pamata klausītājs uz 8080 saglabāja to pašu PID, un pamata konfigurācijas un vietnes Git diff bija tukšs. |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs. |

## Secinājumi

AI pareizi sasaistīja Windows kļūdu ar jau aizņemtu adresi un piedāvāja palaist otru instanci ar atsevišķu konfigurāciju. Salīdzinot klausītāja PID ar sākotnēji palaisto procesu, varēja apstiprināt konkrēto konflikta cēloni. Divi vienlaicīgi HTTP 200 apstiprināja risinājumu, un pamata vietne turpināja darboties.
