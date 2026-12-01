# AI atbilde

- AI rīks: OpenAI Codex CLI ("codex exec").
- Modelis: "gpt-6.2-sol".
- Izpildes datums: 01.12.2026.
- Sesija: atsevišķa tikai teksta sesija lasīšanas režīmā. Risinājums pārbaudīts pēc atbildes saglabāšanas.

## Sākotnējā atbilde

`WinError 10048` nozīmē, ka otrā instance nevarēja piesaistīt TCP adresi `127.0.0.1:18080`. Ņemot vērā, ka pirmā instance jau darbojas ar to pašu adresi, tā ir visticamākais konflikta cēlonis. Konfliktu var radīt arī klausītājs uz `0.0.0.0:18080`, kas aptver visas IPv4 adreses. Izejas kods `1` apstiprina, ka otrās instances palaišana neizdevās. Kļūdas izvadē klausītāja PID nav norādīts.

### Atrodi klausītāju un procesu

Windows PowerShell 5.1 sesijā ar parastām lietotāja tiesībām izpildi:

```powershell
$listeners = Get-NetTCPConnection -State Listen -LocalPort 18080
$listeners | Select-Object LocalAddress, LocalPort, OwningProcess

$listeners.OwningProcess | Sort-Object -Unique | ForEach-Object {
    Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = $_" |
        Select-Object ProcessId, Name, ExecutablePath, CommandLine
}
```

`OwningProcess` ir klausītāja PID. Procesa nosaukums un komandrinda palīdz noteikt, vai tā ir pirmā Python instance. Windows var nerādīt cita lietotāja procesa izpildfaila ceļu vai komandrindu ar pašreizējām tiesībām.

Ja `Get-NetTCPConnection` nav pieejama, izmanto `netstat`:

```powershell
netstat.exe -ano -p tcp | Select-String '^\s*TCP\s+\S+:18080\s+\S+\s+\S+\s+\d+\s*$'
```

Skaties rindas ar stāvokli `LISTENING`. Pēdējā kolonna ir PID. Iepriekšējā `Get-CimInstance` komandā aizstāj `$_` ar šo vērtību.

### Pārbaudi portu `18081` un palaid otro instanci

```powershell
Get-NetTCPConnection -State Listen -LocalPort 18081
```

Ja pamatkomanda nav pieejama, izmanto:

```powershell
netstat.exe -ano -p tcp | Select-String '^\s*TCP\s+\S+:18081\s+\S+\s+\S+\s+\d+\s*$'
```

Ja komanda neatrod nevienu klausītāju, pārbaudes brīdī ports izskatās brīvs. Galīgais apstiprinājums ir sekmīga servera palaišana, jo porta stāvoklis pēc pārbaudes var mainīties.

Repozitorija saknē izveido jaunu failu `.\lab\runtime\05-port-conflict\alternate.json` ar šādu saturu. `site_root` vērtība `site` joprojām norāda uz `lab\site`, jo serveris to rēķina no `lab\`.

```json
{
  "host": "127.0.0.1",
  "port": 18081,
  "site_root": "site"
}
```

Palaid otro instanci no repozitorija saknes:

```powershell
.\start.cmd -ConfigPath .\lab\runtime\05-port-conflict\alternate.json
```

Kamēr abas instances darbojas, citā PowerShell logā no repozitorija saknes pārbaudi otro instanci:

```powershell
.\check.cmd -ConfigPath .\lab\runtime\05-port-conflict\alternate.json
```

## Pārbaudes piezīmes

- `Get-NetTCPConnection` un `netstat` atrada vienu un to pašu klausītāja PID. `Get-CimInstance` parādīja Python procesu ar sākotnējo konfigurāciju.
- Brīvam portam `Get-NetTCPConnection` atgrieza `CmdletizationQuery_NotFound`. To pārbaudīja ar `netstat`, kas neuzrādīja klausītāju uz 18081, un ar sekmīgu palaišanu.
- AI ieteiktā alternatīvā konfigurācija un abu `.cmd` failu izsaukumi darbojās bez labojumiem. [Komandu izvade](evidence/verification.txt)
