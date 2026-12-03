# Ievads

Darba mērķis ir izvērtēt pieejamās mākslīgā intelekta (AI) sistēmas un praktiski parādīt, kā tās var izmantot ikdienas IT sistēmu pārvaldības darbā: plānošanā, izvēlē, ieviešanā, konfigurēšanā, uzturēšanā un kļūdu labošanā.

Darbs sastāv no divām daļām. Teorētiskajā daļā atbildēts uz sešiem tēmas pamatjautājumiem. Praktiskajā daļā veikti 10 eksperimenti ar vienu kopīgu mācību stendu. Katrā eksperimentā AI rīkam nosūtīta konkrēta uzvedne, saglabāta nelabota atbilde, rezultāts pārbaudīts reālā vidē un dokumentēti nepieciešamie labojumi.

Visi materiāli — uzvednes, AI atbildes, skripti un pierādījumi — pieejami projekta repozitorijā mapē `experiments/`.

@@THEORY@@

# Praktiskā daļa

## Mācību stends

Visiem eksperimentiem izmantots viens stends „LAN Party" — spēļu kluba statiska vietne ar katalogu, meklēšanu un pārlūkā saglabātu izlasi. Vietni apkalpo neliels Python standarta bibliotēkas serveris (`lab/server.py`), kas pieņem tikai adresi `127.0.0.1`, pārbauda konfigurāciju un katru HTTP pieprasījumu ieraksta JSONL žurnālā. Palaišanai un pārbaudei izmanto Windows PowerShell skriptus `start.cmd` un `check.cmd`. Konfigurācija (`lab/config/server.json`) nosaka adresi, portu un vietnes sakni. Testa kopijas un pagaidu faili glabājas `lab/runtime/`, kas izslēgta no Git.

Stends ir administratora eksperimentu objekts: tas ļauj droši izmēģināt AI ieteiktās darbības, nepieskaroties reālām sistēmām.

## Metodika

Katrs eksperiments dokumentēts vienādi:

1. Uzdevums un sākotnējie dati, pieņemšanas kritēriji.
2. Izmantotais AI rīks, modelis un precīzi nosūtītā uzvedne (`prompt.md`).
3. Pilna AI atbilde bez labojumiem (`response.md`).
4. Rezultāta pārbaude izolētā vidē un nepieciešamie labojumi.
5. Gala rezultāts ar pierādījumiem (`evidence/`): komandu izvade, ekrānuzņēmumi, CSV, žurnāli.

Izmantoti trīs AI rīki: **Claude** sarunas režīmā (Sonnet 5.5) eksperimentos 01–03, **OpenAI Codex CLI** (`gpt-6.2-sol`) eksperimentos 04–06 un **Claude Code** (`claude-opus-5-5`) eksperimentos 07–10.

## Eksperimentu kopsavilkums

| Nr. | Virziens | Uzdevums | AI rīks | Darbojās ar pirmo atbildi? | Rezultāts |
| --- | --- | --- | --- | --- | --- |
| 01 | Plānošana | Stenda arhitektūras plāns | Claude | Daļēji | Pieņemts ar precizējumiem |
| 02 | Izvēle | Python vs VM vs Docker | Claude | Daļēji | Python izvēle pieņemta |
| 03 | Ieviešana | Palaišanas skripts | Claude | Nē | Pieņemts pēc labojuma |
| 04 | Konfigurēšana | Otra instance uz cita porta | Codex CLI | Daļēji | Pieņemts pēc ceļu labojuma |
| 05 | Kļūdu labošana | Aizņemta porta diagnostika | Codex CLI | Jā | Apstiprināts |
| 06 | Uzturēšana | Pieejamības uzraudzība | Codex CLI | Jā (skripts) | Pieņemts |
| 07 | Uzturēšana | HTTP žurnāla analīze | Claude Code | Daļēji | Skaitļi pareizi, hipotēze labota |
| 08 | Uzturēšana | Rezerves kopija ar SHA-256 | Claude Code | @@R08@@ | @@S08@@ |
| 09 | Kļūdu labošana | Atjaunošana no kopijas | Claude Code | @@R09@@ | @@S09@@ |
| 10 | Uzturēšana | Veco žurnālu tīrīšana | Claude Code | @@R10@@ | @@S10@@ |

## 01. Infrastruktūras plānošana

**Uzdevums.** Lūgt AI izstrādāt lokāla mācību stenda arhitektūru bez mākoņpakalpojumiem, datubāzes un lietotāju kontiem.

**AI rezultāts.** Claude piedāvāja komponentu sadalījumu (statiska vietne, lokāls serveris, konfigurācija, žurnāli), datu plūsmu, izlases glabāšanu pārlūkā un rezerves kopijas pārbaudi trīs līmeņos: integritāte, atjaunošana un darbspēja.

**Pārbaude un labojumi.** Arhitektūra atbilda prasībām, bet piedāvātajam palaišanas piemēram trūka darba mapes noteikšanas, `logs/` mapes sagatavošanas un kļūdu apstrādes. Netika ņemta vērā bloķēta `localStorage` situācija.

**Secinājums.** AI labi strukturē plānu, bet tas nav gatavs, pārbaudīts ieviešanas risinājums. Pierādījumi: `evidence/1.PNG`, `evidence/verification.md`.

## 02. Izvietošanas risinājuma izvēle

**Uzdevums.** Salīdzināt trīs variantus — Python lokāli, Linux VM, Docker — un izvēlēties piemērotāko lokālai statiskai vietnei.

**AI rezultāts.** Salīdzinājuma tabula pēc atkarībām, atkārtojamības un izolācijas; izvēle — Python ar PowerShell skriptiem.

**Pārbaude un labojumi.** Salīdzinot ar oficiālo dokumentāciju, daži apgalvojumi bija pārāk kategoriski: Docker administratora tiesības atkarīgas no instalācijas režīma, Python iespējas — no versijas, un attēla tags nav līdzvērtīgs nemainīgam digest.

**Secinājums.** Izvēle pieņemta, bet tehniskie vispārinājumi jāpārbauda dokumentācijā.

## 03. Palaišanas sagatavošana

**Uzdevums.** Sagatavot Windows PowerShell 5.1 palaišanas skriptu, kas atrod Python 3.10+, atbalsta ceļus ar atstarpēm un nodod izejas kodus.

**AI rezultāts.** Detalizēts skripts ar Python meklēšanu un argumentu citēšanu.

**Pārbaude un labojumi.** Skripts **nedarbojās**: tas noraidīja strādājošu Python ar kodu 10. Cēlonis — funkcijas parametrs `$Args` konfliktēja ar PowerShell automātisko mainīgo `$args`. Pēc pārsaukšanas uz `$ArgumentsToQuote` visi 11 automatizētie scenāriji deva sagaidīto rezultātu; pārbaudīti ceļi ar atstarpēm, cita darba mape un apturēšana ar Ctrl+C. Sākotnējais skripts saglabāts kā kļūdas pierādījums.

**Secinājums.** AI kods var izskatīties pareizs, bet saturēt platformai specifisku kļūdu, ko atklāj tikai palaišana.

## 04. Konfigurācijas maiņa

**Uzdevums.** Ar AI sagatavot vietnes kopiju ar redzamu marķieri uz porta 8081, nemainot pamata stendu uz 8080; pārbaudīt nederīga porta apstrādi.

**AI rezultāts.** PowerShell bloks, kas izveido izolētu kopiju un konfigurāciju.

**Pārbaude un labojumi.** Sagatavošana izdevās, bet trīs palaišanas komandas ar `.\lab\` prefiksu izraisīja `CommandNotFoundException` — AI nepareizi pieņēma skriptu atrašanās vietu. Pēc labojuma HTTP pārbaude apstiprināja jauno portu, SHA-256 salīdzinājums — ka oriģinālie 24 faili nav mainīti.

**Secinājums.** AI nezina konkrētās repozitorija struktūras; ceļi jāsalīdzina ar realitāti.

## 05. Aizņemta porta diagnostika

**Uzdevums.** Pēc faktiskas palaišanas kļūdas noteikt cēloni un droši palaist otru instanci.

**AI rezultāts.** AI pareizi sasaistīja Windows kļūdu ar jau aizņemtu portu un piedāvāja atsevišķu konfigurāciju.

**Pārbaude.** Klausītāja PID salīdzināts ar palaisto procesu; abas instances vienlaikus atgrieza HTTP 200. Vienīgais precizējums — `Get-NetTCPConnection` brīvam portam atgrieza kļūdu, tāpēc izmantots `netstat`.

**Secinājums.** Diagnostikā AI strādāja precīzi; ieteiktās komandas darbojās bez labojumiem.

## 06. Pieejamības uzraudzība

**Uzdevums.** Skripts, kas noteiktu reižu skaitu pārbauda sākumlapu un `health.json` marķieri, raksta CSV un atgriež izejas kodu.

**AI rezultāts.** Skripts ar `HttpClient`, taimautu, CSV izvadi un turpināšanu pēc kļūmes.

**Pārbaude.** Četri scenāriji: darbojošs serveris (3× PASS, kods 0), apturēšana uzraudzības laikā (PASS → FAIL, kods 1), nepareizs marķieris ar HTTP 200 (FAIL), serveris, kas neatbild (taimauts 2,28 s). Labota tikai testa vietnes atrašanās vieta, jo AI to ieteica ārpus servera atļautās saknes.

**Secinājums.** HTTP 200 vien neapstiprina pareizu saturu; AI skripts to korekti pārbaudīja.

## 07. HTTP žurnāla analīze

**Uzdevums.** Analizēt sintētisku 8 rindu JSONL žurnālu: saskaitīt statusus, atrast atkārtotas problēmas, katram secinājumam norādīt rindas, nošķirt faktus no hipotēzēm.

**AI rezultāts.** 4×200 (rindas 1, 2, 5, 8), 4×404 (rindas 3, 4, 6, 7); trīs 404 vienam attēlam `missing-cover.jpg`. AI korekti atteicās secināt uzbrukumu. Kā „visticamāko" cēloni AI nosauca salauztu atsauci vietnes HTML/CSS/JS failos.

**Pārbaude un labojumi.** Neatkarīgs Python skripts (`verify.py`) apstiprināja visus skaitļus un rindu atsauces (10/10). Taču vietnes failos atsauces uz `missing-cover.jpg` **nav** — AI galvenā hipotēze atspēkota. Faktiskais stenda žurnāls apstiprināja: 404 rodas tikai, ja šo adresi pieprasa manuāli. Labotais secinājums — vietne nav jālabo.

**Secinājums.** AI ir labs žurnālu pirmais filtrs, bet cēloņu secinājumi jāpārbauda sistēmā.

## 08. Rezerves kopijas izveide

**Uzdevums.** PowerShell 5.1 skripts, kas arhivē `lab/site` un `lab/config` unikālā ZIP ar SHA-256 manifestu, nepārraksta iepriekšējos arhīvus un neiekļauj `.git` vai `runtime`.

**AI rezultāts.** AI apzināti izvēlējās `System.IO.Compression.ZipArchive`, nevis `Compress-Archive`, jo PowerShell 5.1 versija ieraksta ceļus ar `\`. Nepārrakstīšanu nodrošina `FileMode.CreateNew`; manifests glabājas arhīvā un blakus tam. AI pareizi norādīja, ka pārlūka izlase (`localStorage`) kopijā neietilpst.

**Pārbaude.** @@V08@@

## 09. Atjaunošana no rezerves kopijas

**Uzdevums.** Atjaunot 08 arhīvu jaunā izolētā mapē, pārbaudīt visus SHA-256, atpazīt bojātu failu un palaist atjaunoto vietni uz brīva porta.

**AI rezultāts.** Skripts pārbauda katru arhīva ceļu pirms izvilkšanas (aizsardzība pret „zip slip"), nekad nepārraksta failus, ziņo `MISSING`, `MISMATCH`, `EXTRA` un izveido konfigurāciju ar OS piešķirtu brīvu portu. AI atklāti norādīja, ka arhīva struktūru ņēma no 08 skripta koda, jo faktiskais arhīvs tā vidē nebija pieejams.

**Pārbaude.** @@V09@@

## 10. Veco žurnālu tīrīšana

**Uzdevums.** Skripts veco `.jsonl` žurnālu dzēšanai tikai testa mapē, ar `-WhatIf`, bez rekursijas, ar aizsardzību pret ceļiem ārpus mapes un reparse points.

**AI rezultāts.** Ceļš tiek atrisināts absolūti un salīdzināts ar fiksētu sakni; katrs ceļa posms pārbaudīts uz junction/symlink. AI pats pamanīja robežas testa problēmu: fails, kas izveidots „tieši pirms N dienām", palaišanas brīdī jau ir dažas sekundes vecāks — tāpēc pievienots parametrs `-NowUtc` atkārtojamam testam.

**Pārbaude.** @@V10@@

# Secinājumi

1. **AI būtiski paātrina IT pārvaldības darbus.** Visos 10 piemēros AI dažu minūšu laikā sagatavoja lietojamu plānu, salīdzinājumu, skriptu vai analīzi.
2. **Pirmā atbilde bieži nav galīgā.** Tikai 4 no 10 eksperimentiem (05, 06, 09, 10) AI rezultāts darbojās bez labojumiem. Kļūdas bija tipiskas: platformas specifika (`$args` konflikts 03, komats metodes izsaukumā 08), nepareizi pieņemti ceļi (04, 06), pārāk kategoriski apgalvojumi (02) un nepamatota cēloņa hipotēze (07).
3. **Neatkarīga pārbaude ir obligāta.** Kļūdas atklāja tikai reāla palaišana, kontrolsummu salīdzināšana un neatkarīga datu skaitīšana. AI pašvērtējums nebija pietiekams.
4. **Labi uzrakstīta uzvedne uzlabo drošību.** Ja uzvednē skaidri prasīts `-WhatIf`, ceļu validācija, nepārrakstīšana un aizsardzība pret reparse points, AI to ievieš.
5. **Drošības riski ir reāli.** Datus pirms nosūtīšanas jāanonimizē, AI komandas jāizpilda tikai izolētā vidē, un AI aģentiem jādod minimālas tiesības.
6. **AI ir administratora palīgs, nevis aizvietotājs.** Atbildība par sistēmu un lēmumiem paliek cilvēkam.

# Avoti

- OWASP Top 10 for Large Language Model Applications — https://owasp.org/www-project-top-10-for-large-language-model-applications/
- NIST AI Risk Management Framework — https://www.nist.gov/itl/ai-risk-management-framework
- Microsoft Copilot for Security dokumentācija — https://learn.microsoft.com/copilot/security/
- Ražotāju produktu lapas: ServiceNow, Datadog, Dynatrace, Splunk, Elastic, AWS, Google Cloud, GitHub, Red Hat, Cisco, Juniper.
- Projekta repozitorijs ar visu eksperimentu uzvednēm, AI atbildēm un pierādījumiem — https://github.com/Maksims-S/isp
