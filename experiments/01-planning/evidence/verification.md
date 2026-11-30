# Arhitektūras priekšlikuma izvērtējums

## Materiāli un pārbaudes robežas

- Ievads: precīzā saglabātā uzvedne `../prompt.md`.
- Atbilde: `../response.md`, Claude; ekrānuzņēmumā `1.PNG` redzams **Sonnet 5.5**, režīms **Medium**. Tā ir saskarnes etiķete, nevis neatkarīgi noteikta modeļa iekšējā versija.
- Sarunas datums: **30.11.2026**, kā to norādījis eksperimenta veicējs. Ekrānuzņēmums pats datumu neapstiprina.
- Izvērtējums sagatavots **01.12.2026 ar Codex palīdzību**: apskatīts ekrānuzņēmums, izlasīta atbilde, pārbaudīti galvenie tehniskie apgalvojumi dokumentācijā un salīdzināts ar esošā stenda pirmkodu.
- Salīdzināšanas bāze: Git komits `c2a523967621d205d1bea0c6cb08c8b8b334a0fe`; pārbaudes vidē Python **3.12.0**, PowerShell **5.1.19041.5369**. Šīs ir izvērtēšanas vides versijas, nevis apgalvojums par Claude sarunas vidi.

Šis ir plānošanas eksperiments. Claude piedāvātais `run.ps1` šajā pārbaudē nav palaists; nav veikti rezerves kopēšanas, atjaunošanas vai pārlūka veiktspējas mērījumi. Tie ir atsevišķu eksperimentu uzdevumi. Jau gatavais stends izmantots salīdzināšanai; netiek apgalvots, ka tas izveidots pēc šīs atbildes.

## Prasību atbilstība

| Prasība | Claude priekšlikums | Pārbaude un vērtējums |
| --- | --- | --- |
| Lokāls Windows stends 2–3 dalībniekiem | Katram sava kopija, Python un PowerShell | Atbilst arhitektūras līmenī. Šie komponenti ir arī mūsu stendā. Palaišana visu dalībnieku datoros šeit nav pārbaudīta. |
| Bez mākoņa, datubāzes un kontiem | Statiski faili un pārlūka loģika | Atbilst. Priekšlikumā nav obligāta attālināta servisa vai datubāzes. |
| Katalogs un meklēšana | `catalog.json`, `fetch`, filtrēšana JavaScript | Atbilst kā risinājuma variants. Mūsu katalogs ir masīvs `lab/site/assets/app.js`; atsevišķs JSON nav obligāts un tā trūkums nav kļūda. |
| Izlase pārlūkā | Spēļu ID glabāšana `localStorage` | Atbilst. MDN apstiprina datu piesaisti izcelsmei un saglabāšanu starp sesijām. Mūsu JS lieto to pašu principu; skatīt ierobežojumu par bloķētu krātuvi. |
| Porta maiņa | `-Port` un `python -m http.server` | Atbilst idejas līmenī: Python CLI atbalsta portu, `--bind` un `--directory`. Mūsu stends portu lasa no `lab/config/server.json`. Piedāvātais skripts nav pārbaudīts izpildē. |
| HTTP žurnāli | `stderr` novirzīšana uz failu, atsevišķs analizators | Atbilst principā. Python dokumentē žurnāla izvadi uz `stderr`. Mūsu serveris lieto pielāgotu JSONL ar laukiem `timestamp`, `client`, `method`, `path`, `status`; Claude paredzētais teksta žurnāla parsētājs nebūtu automātiski piemērojams mūsu JSONL. |
| Rezerves kopijas pārbaude | SHA-256, izpakošana testa mapē, atjaunotās vietnes HTTP pārbaude | Atbilst plānam. Pareizi norādīts, ka pārlūka izlase failu kopijā neietilpst. Reāla arhivēšana un atjaunošana šajā eksperimentā nav veikta. |
| Datu plūsma un glabāšanas vietas | Atsevišķi `site/`, `tools/`, `logs/`, `backups/` un pārlūka krātuve | Atbilst. Publicējamā vietne ir nodalīta no uzturēšanas datiem; pārņemams princips. Mūsu pagaidu dati ir `lab/runtime/`. |
| Fakti, pieņēmumi un resursu prasības | Atsevišķas sadaļas, nav izdomātu CPU/RAM mērījumu | Pamatā atbilst. Atbilde skaidri atzīst, ka izpildes testi nav veikti. Daži vispārinājumi jāprecizē, kā norādīts zemāk. |

## Konstatētie precizējumi

1. **Palaišanas piemērs ir atkarīgs no darba mapes.** `--directory site` un `logs\access.log` ir relatīvi ceļi; nav fiksēta projekta sakne vai `-WorkingDirectory`. Tas ir pieņēmums, kas jānorāda vai jānovērš, veidojot īsto skriptu. Mūsu `Start-Lab.ps1` nosaka sakni pēc `$PSScriptRoot`.
2. **Nav sagatavota žurnālu mape un pilna kļūdu apstrāde.** Piemērs pats neizveido `logs/`, nepārbauda Python versiju/atrašanās vietu un negaida servera gatavību. `Start-Process` atbalsta `-Wait` un `-PassThru`, bet paraugā tie nav izmantoti. Tādēļ to nevar uzskatīt par jau pārbaudītu gatavu izvietošanas skriptu.
3. **Porta iepriekšēja pārbaude nav garantija.** Starp pārbaudi un palaišanu portu var aizņemt cits process; jāapstrādā arī faktiskās servera palaišanas rezultāts. Mūsu serveris Windows vidē papildus lieto ekskluzīvu adreses piesaisti.
4. **Jāatšķir parauga minimums no mūsu projekta prasībām.** Python `--directory` pievienots 3.7, kā norādīts atbildē. Taču mūsu palaišanas skripts prasa Python 3.10+; projekta instrukcijās saglabājam šo prasību.
5. **`localStorage` nav garantēti pieejams visos režīmos.** MDN apraksta `SecurityError`, ja pārlūka politika neļauj saglabāt datus. Mūsu JS ķer krātuves kļūdas un piedāvā izlasi atmiņā. Šo kļūmes ceļu vajadzētu iekļaut arī arhitektūras aprakstā.
6. **Ugunsmūra paziņojumu nedrīkst uzskatīt par garantētu.** Apgalvojums, ka, pārejot uz `0.0.0.0`, Windows noteikti prasīs atļauju un vietne būs pieejama tīklā, nav pierādīts mūsu vidē. Tas atkarīgs no ugunsmūra noteikumiem un tīkla apstākļiem. Šajā stendā saglabājam tikai `127.0.0.1`; tīkla piekļuvi neesam testējuši.

Šie ir izvērtēšanas secinājumi un ieteikumi; sākotnējais Claude atbildes teksts nav pārrakstīts. Priekšlikuma atšķirības no mūsu mapju nosaukumiem vai JSONL formāta pašas par sevi nav AI kļūdas.

## Pieņemtais lēmums

**Lēmums: arhitektūras priekšlikums pieņemts ar precizējumiem.** Saglabājam esošo stendu: HTML/CSS/JavaScript, Python standarta bibliotēkas serveri, PowerShell un pārlūka izlasi. Nemainām projektu uz Claude piedāvāto mapju struktūru tikai nosaukumu saskaņošanas dēļ.

AI bija noderīgs komponentu, datu plūsmas un pārbaudāma atjaunošanas plāna formulēšanā. Cilvēka pārbaude bija nepieciešama, lai nošķirtu arhitektūras ideju no nepārbaudīta skripta un precizētu ceļus, kļūdu apstrādi un vides ierobežojumus. Kopsavilkums: **eksperiments veikts; arhitektūras priekšlikums pieņemts ar precizējumiem; ieviešanas eksperimenti vēl jāveic**.

## Pārbaudes avoti

- [Python `http.server`](https://docs.python.org/3/library/http.server.html) — CLI parametri, `stderr` žurnāli un moduļa ierobežojumi.
- [MDN: `localStorage`](https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage) — izcelsme, saglabāšana un krātuves kļūmes.
- [Microsoft: `Start-Process`, PowerShell 5.1](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process?view=powershell-5.1) — darba mape, izvades novirzīšana un procesa gaidīšanas parametri.
