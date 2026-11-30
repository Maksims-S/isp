# AI atbilde

**Statuss:** eksperiments veikts; risinājums pieņemts pēc dokumentētā skripta labojuma un pārbaudēm.

**Mūsu pieņemtais lēmums:** Risinājums pieņemts pēc labojuma: pārbaudītais solution.ps1 atbilst prasībām. Sākotnējais solution.original.ps1 nedarbojās un ir saglabāts kā pierādījums.

- AI rīks: Claude
- Modelis (saskarnē): Sonnet 5.5; režīms Medium. Apstiprināts ekrānuzņēmumā `evidence/3.PNG`.
- Izpildes datums: 30.11.2026

## Sākotnējā atbilde

Zemāk sākotnējais atbildes teksts bez labojumiem. Sākotnējais skripts: solution.original.ps1. Labotais variants: solution.ps1.

Skripts ir sagatavots: `experiments/03-startup/solution.ps1`. Es to nepalaidu, jo šeit nav Windows PowerShell 5.1, tāpēc pārbaudi to pie sevis ar scenārijiem zemāk.

## Ko skripts dara

1. Repozitorija sakni nosaka no `$PSScriptRoot` (`experiments\03-startup` → divi līmeņi uz augšu), tāpēc darbojas no jebkuras darba mapes un ceļos ar atstarpēm.
2. Pārbauda, vai pastāv `lab\server.py` un konfigurācijas fails (pēc noklusējuma `lab\config\server.json`).
3. Atrod Python:
   - ar `-PythonPath` izmanto tikai norādīto (pilns vai relatīvs ceļš, vai komandas nosaukums);
   - bez tā izmēģina `py -3`, `python`, `python3`.
4. Katru kandidātu palaiž ar īsu `-c` pārbaudi un nolasa versiju. Microsoft Store "stub" un nestrādājoši kandidāti tiek izlaisti. Prasība ir 3.10+.
5. Serveri palaiž priekšplānā ar pilniem ceļiem un citēšanu, kas der ceļiem ar atstarpēm. Bērnprocess izmanto to pašu konsoli, tāpēc Ctrl+C sasniedz Python.
6. Servera iziešanas kodu atdod nemainītu, arī pēc Ctrl+C (`finally` bloks izpildās arī tad).

Relatīvs `-ConfigPath` tiek skaidrots no pašreizējās mapes. Skripta ziņojumi ir angļu valodā un tikai ASCII, jo PowerShell 5.1 nolasa failu bez BOM kā ANSI un latviešu burti sabojātos.

## Iziešanas kodi

| Kods | Nozīme |
|---|---|
| 10 | Python nav atrasts vai versija < 3.10 |
| 11 | trūkst `server.py` vai konfigurācijas faila |
| 12 | neizdevās startēt Python procesu |
| pārējie | servera kods bez izmaiņām (`1` startēšanas kļūdai, `0` pēc Ctrl+C) |

Skriptu ir ērti pārbaudīt ar `-File` un `$LASTEXITCODE`. Izpildes politiku var apiet tikai šim procesam:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\experiments\03-startup\solution.ps1
$LASTEXITCODE
```

## Kā pārbaudīt kļūdu scenārijus

Projekta failus nemainiet, bet izmantojiet pagaidu kopijas un parametrus.

- **Normāla palaišana un Ctrl+C:** palaidiet, atveriet `http://127.0.0.1:8080`, nospiediet Ctrl+C. Gaidāms `$LASTEXITCODE` = 0.
- **Palaišana no citas mapes un ceļš ar atstarpēm:** nokopējiet repozitoriju uz `C:\Temp\lab test` un palaidiet, atrodoties `C:\`:
  `& "C:\Temp\lab test\experiments\03-startup\solution.ps1"`
- **Nav Python (kods 10):** `-PythonPath C:\nav\python.exe`
- **Par vecu Python (kods 10):** pagaidu mapē izveidojiet `old.cmd` ar saturu `@echo 3 9 0` un norādiet to caur `-PythonPath`. Skripts to uztvers kā 3.9.
- **Trūkst `server.py` (kods 11):** izdzēsiet failu repozitorija kopijā pagaidu mapē, nevis oriģinālā.
- **Trūkst konfigurācijas (kods 11):** `-ConfigPath .\nav-tāda.json`
- **Nederīga konfigurācija (kods 1):** pagaidu mapē izveidojiet JSON ar, piemēram, `"host": "0.0.0.0"`, `"port": 80` vai bojātu JSON, un norādiet to caur `-ConfigPath`. Serveris izdrukā `Startup failed: ...` un atgriež 1.
- **`site_root` nederīgs vai nav `index.html` (kods 1):** konfigurācijā ar `site_root` uz neesošu mapi, piemēram, `"site_root": "site/nav"`.
- **Ports aizņemts (kods 1):** palaidiet pirmo instanci un otrā logā to pašu skriptu. Otrā beigsies ar kodu 1.

## Divas lietas, ko pārbaudīt

- Ctrl+C iziešanas koda saglabāšana balstās uz `exit` izsaukumu `finally` blokā. To var pārbaudīt tikai īstā PowerShell 5.1, tāpēc ar Ctrl+C scenāriju sāciet. Ja kods nav 0, ziniet, ka tā ir vienīgā vieta, kur skripts var atšķirties no cerētā.
- Skripts pats nepārbauda `site_root` vai JSON saturu, to dara `server.py`. Tas izvairās no divu validāciju dublēšanas, un kļūdas kods tik un tā nonāk līdz jums.

## Papildu saruna

Papildu Claude sarunas šajā izrakstā nav pievienotas.

## Cilvēka labojumi

Ar Codex palīdzību reproducēta kļūda: Join-WinArgs parametrs $Args konfliktē ar automātisko $args. Pēc pārsaukšanas uz $ArgumentsToQuote serveris sāk darboties. Sākotnējais skripts saglabāts solution.original.ps1; atbildes teksts nav mainīts. Faktiskie testi un pārbaudes robežas: [evidence/verification.md](evidence/verification.md).
