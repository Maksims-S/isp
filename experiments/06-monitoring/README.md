# 06. Pieejamības uzraudzība

**Statuss:** veikts. AI uzraudzības skripts pieņemts pēc praktiskās pārbaudes. Labota viena testa vietnes izveides norāde.

**Izpilde:** uzdevums veikts ar Codex pēc lietotāja pieprasījuma. Grupas dalībnieka vārds jānorāda kopējā ieguldījumu uzskaitē.

## Mērķis

Izmēģināt AI sagatavotu Windows PowerShell skriptu, kas noteiktu reižu skaitu pārbauda LAN Party sākumlapu un statisko `health.json` marķieri. Pārbaudīt, vai tas pieraksta stāvokļa izmaiņas CSV un atgriež atbilstošu izejas kodu.

## Priekšnosacījumi

Windows PowerShell 5.1 un Python 3.10+. Pārbaudē izmantoti atsevišķi lokālie porti 18082 un 18083. Taimauta pārbaudei izvēlēts brīvs ports no sistēmas.

## Kā atkārtot pārbaudi

1. Repozitorija saknē sagatavo testa konfigurāciju, ja tā vēl nepastāv. Pārbaudi, vai ports 18082 ir brīvs, un pirmajā terminālī palaid testa serveri.

   ```powershell
   New-Item -ItemType Directory -Force -Path .\lab\runtime\06-monitoring | Out-Null
   $config = '.\lab\runtime\06-monitoring\live.json'
   if (-not (Test-Path -LiteralPath $config)) {
       @{ host = '127.0.0.1'; port = 18082; site_root = 'site' } |
           ConvertTo-Json | Set-Content -LiteralPath $config -Encoding UTF8
   }
   .\start.cmd -ConfigPath $config
   ```

2. Otrā terminālī no repozitorija saknes palaid trīs ciklus, kamēr serveris darbojas.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\experiments\06-monitoring\solution.ps1 -ConfigPath .\lab\runtime\06-monitoring\live.json -Count 3 -IntervalSeconds 1 -TimeoutSeconds 2 -CsvPath '06-monitoring/healthy.csv'
   $LASTEXITCODE
   Import-Csv -LiteralPath .\lab\runtime\06-monitoring\healthy.csv
   ```

   Sagaidāmas trīs `PASS` rindas un izejas kods `0`. Norādītais CSV fails tiek pārrakstīts, sākot jaunu uzraudzības reizi.

3. Otrajā terminālī palaid uzraudzību vēlreiz. Kad parādās pirmais `PASS`, nospied Ctrl+C testa servera terminālī un ļauj uzraudzībai pabeigt visus ciklus.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\experiments\06-monitoring\solution.ps1 -ConfigPath .\lab\runtime\06-monitoring\live.json -Count 4 -IntervalSeconds 5 -TimeoutSeconds 2 -CsvPath '06-monitoring/interrupted.csv'
   $LASTEXITCODE
   Import-Csv -LiteralPath .\lab\runtime\06-monitoring\interrupted.csv
   ```

   Sagaidāmas četras rindas, vismaz viens `PASS` pirms apturēšanas, `FAIL` pēc tās un izejas kods `1`. Manuālajā piemērā dots 5 sekunžu intervāls. Faktiskajā automatizētajā pārbaudē Ctrl+C notikums tika nosūtīts testa servera atsevišķajai konsolei ar 2 sekunžu intervālu starp uzraudzības cikliem.

4. Nepareiza marķiera pārbaudei izmanto [laboto testa vietnes sagatavošanu](response.md#labotā-testa-vietnes-sagatavošana). Sagaidāms HTTP 200 abiem failiem, `FAIL` katrā ciklā un izejas kods `1`.

## Pieņemšanas kritēriji

- [x] Darbojošs serveris deva trīs `PASS` rindas CSV un kodu `0`.
- [x] Apturot serveri pēc pirmā `PASS`, tajā pašā reizē sekoja trīs `FAIL` un kods `1`. Nepareizs marķieris ar HTTP 200 deva divus `FAIL` un kodu `1`.
- [x] Sintētisks serveris saņēma abus pieprasījumus un neatbildēja. Viena cikla pārbaude ar vienas sekundes taimautu katram pieprasījumam beidzās 2,28 sekundēs ar vienu `FAIL` rindu un kodu `1`. Pēc pēdējā cikla skripts negaidīja 30 sekunžu intervālu.

## Pierādījumi

- [prompt.md](prompt.md) un [response.md](response.md) — uzvedne un pilna sākotnējā atbilde no atsevišķas Codex CLI sesijas.
- [solution.ps1](solution.ps1) — pārbaudītais skripts no sākotnējās AI atbildes.
- [evidence/verification.txt](evidence/verification.txt) — faktiskā komandu izvade un pārbaudītie izejas kodi.
- CSV rezultāti — [darbojošs serveris](evidence/healthy.csv), [apturēts uzraudzības laikā](evidence/interrupted.csv), [sintētisks nepareizs marķieris](evidence/bad-marker.csv) un [sintētisks taimauts](evidence/timeout.csv).

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | `a9c18e185e04e76a1c73794718d666f52581b45b`, Windows PowerShell 5.1.19041.6456, Python 3.14.10 |
| AI rīks, modelis, izpildes datums | OpenAI Codex CLI, `gpt-6.2-sol`, 01.12.2026 |
| Pirmās atbildes rezultāts | Uzraudzības skripts sekmīgi pārbaudīts bez koda izmaiņām. Piedāvātā nepareizā marķiera testa vietne neatradās atļautajā saknē. |
| Labojums | Testa vietni izveidoja zem `lab/runtime/sites/`. Pārbaudēs izmantoja atsevišķus portus un salīdzināja CSV rindu skaitu, kārtas numurus, laikus un statusus. |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs. |

## Secinājumi

AI sagatavoja skriptu, kas turpināja pārbaudes pēc pirmās kļūmes un saglabāja stāvokļa pāreju CSV. Eksperiments parādīja, ka HTTP 200 vien neapstiprina pareizu saturu. Pirms nepareizā marķiera testa izpildes bija jāpārbauda stenda atļautās vietņu saknes. Atsevišķais taimauta tests apstiprināja, ka skripts pabeidz ciklu arī tad, ja HTTP atbildes netiek saņemtas.
