# AI atbilde

**Statuss:** atbilde iegūta un izvērtēta; arhitektūras priekšlikums pieņemts ar precizējumiem.

**Mūsu pieņemtais lēmums:** Arhitektūras priekšlikums pieņemts ar precizējumiem; saglabāt esošo stendu un ņemt vērā evidence/verification.md norādītos ierobežojumus.

- AI rīks: Claude
- Modelis (saskarnē): Sonnet 5.5; režīms Medium. Apstiprināts ekrānuzņēmumā `evidence/1.PNG`.
- Izpildes datums: 30.11.2026

## Sākotnējā atbilde

Zemāk saglabāts sākotnējais Claude atbildes teksts. Izvērtējums pievienots atsevišķi: [verification.md](evidence/verification.md).

# Arhitektūras priekšlikums: spēļu kluba statiskā vietne (lokāls demonstrācijas stends)

Šis ir projektēšanas priekšlikums. Es neesmu neko palaidis un testējis uz jūsu datoriem, tāpēc "pārbaudīti fakti" nozīmē dokumentētu, plaši zināmu uzvedību, nevis jūsu vidē veiktu mērījumu. Tos var pārbaudīt ar sadaļā 7 aprakstītajiem testiem.

## 1. Mērķis un robežas

- Katrs no 2–3 dalībniekiem palaiž vietni savā Windows datorā, bez mākoņa, datubāzes un kontiem.
- Funkcijas: katalogs, meklēšana, izlase pārlūkā.
- Uzturēšanas funkcijas: porta maiņa, HTTP žurnālu analīze, rezerves kopijas pārbaude.

## 2. Komponenti

| Komponents | Risinājums | Loma |
|---|---|---|
| Vietnes saturs | HTML, CSS, JavaScript mapē `site/` | Lietotāja saskarne |
| Kataloga dati | `site/data/catalog.json` | Datubāzes vietā; katrai spēlei `id`, nosaukums, žanrs, spēlētāju skaits, apraksts |
| Meklēšana | JavaScript pārlūkā, filtrē ielādēto JSON | Bez servera loģikas |
| Izlase | `localStorage`, saglabā tikai spēļu `id` | Bez kontiem; dati paliek konkrētajā pārlūkā |
| Tīmekļa serveris | Python `http.server` | Atdod statiskos failus un raksta piekļuves žurnālu |
| Palaišanas skripts | `tools/run.ps1 -Port 8080` | Porta maiņa un žurnāla novirzīšana uz failu |
| Žurnālu analīze | `tools/analyze-logs.ps1` | Pieprasījumu skaits, statusa kodi, populārākie ceļi, 404 saraksts |
| Rezerves kopija | `tools/backup.ps1` un `tools/verify-backup.ps1` | Arhīvs, kontrolsummas un atjaunošanas tests |
| Versiju kontrole (pieņēmums) | Git vai kopīga mape | Satura sinhronizācija starp dalībniekiem |

Ieteicamā struktūra:

```
klubs/
  site/            (index.html, css/, js/, data/catalog.json)
  tools/           (run.ps1, analyze-logs.ps1, backup.ps1, verify-backup.ps1)
  logs/            (access.log)
  backups/
  README.md
```

Piemērs `run.ps1`:

```powershell
param([int]$Port = 8080)
if (Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue) {
    Write-Error "Ports $Port ir aizņemts"; exit 1
}
Start-Process python -ArgumentList "-m http.server $Port --bind 127.0.0.1 --directory site" `
    -RedirectStandardError "logs\access.log" -NoNewWindow
```

Skriptu vajag pārbaudīt. Piemēram, `Start-Process` faila pārrakstīšanas uzvedība un `python` atrašanās `PATH` var atšķirties starp datoriem.

## 3. Datu plūsma

1. Dalībnieks palaiž `run.ps1`, un serveris sāk klausīties norādītajā portā.
2. Pārlūks atver `http://127.0.0.1:PORT/`, un serveris atdod `index.html`, CSS un JS.
3. Katrs pieprasījums tiek ierakstīts `logs/access.log`.
4. JavaScript ar `fetch` ielādē `catalog.json` atmiņā.
5. Meklēšana filtrē šo masīvu pārlūkā, un serveris par to neko nezina.
6. Spēles pievienošana izlasei ieraksta `id` `localStorage`, un saraksts tiek pārzīmēts no kataloga un izlases `id`.
7. `analyze-logs.ps1` nolasa žurnālu un izveido kopsavilkumu.
8. `backup.ps1` arhivē `site/` un `tools/` un izveido SHA-256 manifestu. `verify-backup.ps1` pārbauda arhīvu (sk. 6. sadaļu).

## 4. Minimālās programmatūras prasības

- Windows 10 vai 11 (pieņēmums, jo konkrētas versijas jūs nenorādījāt).
- Python 3.7 vai jaunāks, jo `--directory` parametrs parādījās 3.7 versijā.
- PowerShell 5.1, kas ir iebūvēts Windows; skripti jāraksta saderīgi ar to.
- Mūsdienīgs pārlūks ar `fetch` un `localStorage` atbalstu (Edge, Chrome, Firefox).
- Neobligāti: Git un VS Code.
- Nav vajadzīgs: Docker, Node.js, datubāze un interneta pieslēgums (ja neizmanto ārējas bibliotēkas vai fontus).

## 5. Fakti un pieņēmumi

**Dokumentēti fakti (jāpārbauda uz jūsu datoriem)**
- `python -m http.server` atbalsta portu kā argumentu, `--bind` un (kopš 3.7) `--directory`.
- Tas raksta piekļuves žurnālu uz `stderr` Common Log Format līdzīgā formātā, tāpēc to var novirzīt uz failu un parsēt.
- Pārlūki parasti bloķē `fetch` no `file://` adresēm, tāpēc vietnei vajag lokālu serveri.
- `localStorage` ir piesaistīts izcelsmei (protokols, resursdators un ports). Mainot portu, mainās izcelsme, un izlase "pazūd", lai gan dati ir saglabāti zem iepriekšējā porta.
- `http.server` nav paredzēts publiskai produkcijai, bet lokālam demo tas der.

**Pieņēmumi (nav pārbaudīti)**
- Katalogs ir neliels, simtiem līdz dažiem tūkstošiem ierakstu, un meklēšana pārlūkā ir pietiekami ātra.
- `localStorage` ietilpība pietiek, jo tiek glabāti tikai `id`.
- Dalībniekiem jau ir vai var uzinstalēt Python.
- Noklusējuma ports 8080 parasti ir brīvs.
- Satura sinhronizācijai tiks izmantots Git vai kopīga mape.
- Piekļuve tiek veikta tikai no `127.0.0.1`.

## 6. Rezerves kopijas pārbaude

Pārbaudei jābūt trīs līmeņu, jo arhīva izveide vien nepierāda, ka to var atjaunot:

1. **Integritāte:** pēc arhivēšanas `Get-FileHash` izveido SHA-256 katram failam, un `verify-backup.ps1` atver arhīvu un salīdzina kontrolsummas.
2. **Atjaunošana:** arhīvs tiek izpakots pagaidu mapē un salīdzināts ar oriģinālu.
3. **Darbspēja:** no atjaunotās kopijas tiek palaists serveris citā portā un veikts dūmu tests: `index.html` atgriež 200, `catalog.json` ir derīgs JSON ar gaidīto ierakstu skaitu.

Atsevišķi jāatzīmē, ka izlase atrodas pārlūkā un šajā kopijā neietilpst. Ja tas ir svarīgi, var pievienot "Eksportēt/importēt izlasi" pogu, kas saglabā un nolasa JSON failu.

## 7. Ierobežojumi

- **Izlase nesinhronizējas** starp datoriem, pārlūkiem un profiliem, un to nodzēš pārlūka datu tīrīšana vai privātais režīms.
- **Porta maiņa = jauna izlase** (sk. 5. sadaļu). To var mazināt, fiksējot noklusējuma portu vai pievienojot izlases eksportu.
- **Žurnāls ir minimāls:** nav lietotāju identifikācijas, un visi pieprasījumi nāk no `127.0.0.1`, tāpēc analīze rāda saturu un kļūdas, nevis lietotājus.
- **Nav piekļuves kontroles vai šifrēšanas.** Ar `--bind 127.0.0.1` serveris nav pieejams tīklā. Ja to nomainīs uz `0.0.0.0`, Windows ugunsmūris prasīs atļauju, un vietne būs redzama lokālajā tīklā.
- **Meklēšana ir tikai pārlūkā:** viss katalogs tiek lejupielādēts uzreiz, un nav relevances vai neskaidrās meklēšanas, ja to neimplementē.
- **Katalogu rediģē ar roku** (JSON), un kļūda formātā salauž ielādi. Vajag vienkāršu validācijas skriptu.
- **Veiktspēja nav izmērīta.** Šeit nav CPU, RAM vai atbildes laika skaitļu, jo tādus nevar godīgi norādīt bez mērījumiem.

## 8. Kā iegūt mērījumus

- RAM un CPU: sākt ar Task Manager vai `Get-Process python | Select CPU, WorkingSet`.
- Kataloga ielādes un meklēšanas laiks: pārlūka DevTools cilnes Network un Performance.
- Skriptu ilgums: `Measure-Command { .\tools\backup.ps1 }`.
- Katalogu testēt ar vairākiem izmēriem, piemēram 100, 1000 un 5000 ierakstiem, un reģistrēt rezultātus katrā datorā atsevišķi.

## 9. Ieteicamā pieņemšanas pārbaude

1. Vietne atveras uz noklusējuma porta un uz cita porta (`-Port 9090`).
2. Aizņemts ports dod skaidru kļūdas ziņu.
3. Meklēšana atrod ierakstus pēc nosaukuma un žanra.
4. Izlase saglabājas pēc pārlūka restartēšanas.
5. `analyze-logs.ps1` pareizi saskaita pieprasījumus un parāda 404.
6. Rezerves kopijas pārbaude atklāj mākslīgi sabojātu failu (negatīvais tests).

Ja vēlaties, varu sagatavot šo priekšlikumu kā rediģējamu dokumentu vai uzrakstīt konkrētos skriptus (`analyze-logs.ps1`, `backup.ps1`, `verify-backup.ps1`).

## Papildu saruna

Papildu sarunas šajā izrakstā nav pievienotas.

## Cilvēka labojumi

Sākotnējā atbilde nav labota. Ar Codex palīdzību sagatavotās piezīmes, avotu pārbaude un salīdzinājums ar stendu: [evidence/verification.md](evidence/verification.md).
