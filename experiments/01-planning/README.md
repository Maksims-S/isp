# 01. Infrastruktūras plānošana

**Statuss:** veikts; arhitektūras priekšlikums pieņemts ar precizējumiem.

**Pieņemtais lēmums:** saglabāt esošo HTML/CSS/JavaScript, Python un PowerShell stendu. AI priekšlikumu izmantot kā pārbaudītu plānošanas pamatu ar dokumentētajiem precizējumiem, nepārņemot nepārbaudīto palaišanas paraugu kā gatavu risinājumu.

**Sarunas izpildītājs:** vēl jānorāda faktiskais grupas dalībnieks. Izvērtējuma dokumentēšanā izmantota Codex palīdzība.

## Mērķis

Izvērtēt, kā AI palīdz plānot nelielas vietnes infrastruktūru: komponentus, datu plūsmu, glabāšanu, programmatūras prasības un ierobežojumus.

## Faktiski izmantotie materiāli

- [prompt.md](prompt.md) — saglabātā uzvedne latviešu valodā ar Windows lokālā stenda prasībām.
- [response.md](response.md) — pilns sākotnējais Claude atbildes teksts un sarunas metadati.
- [evidence/1.PNG](evidence/1.PNG) — redzama uzvedne, atbildes sākums un modeļa etiķete **Sonnet 5.5**, režīms **Medium**.
- [evidence/verification.md](evidence/verification.md) — prasību pārbaude, dokumentācijas avoti, konstatētie precizējumi un lēmums.

## Veiktā pārbaude

Izlasīta saglabātā atbilde, apskatīts ekrānuzņēmums, galvenie tehniskie apgalvojumi salīdzināti ar Python, MDN un Microsoft dokumentāciju. Priekšlikums salīdzināts ar jau sagatavotā stenda pirmkodu. Izvērtējums sagatavots ar Codex palīdzību.

Šajā eksperimentā nav palaists Claude piedāvātais `run.ps1`, nav veikta arhivēšana/atjaunošana un nav iegūti CPU/RAM mērījumi. Šis ir arhitektūras plānošanas un izvērtēšanas piemērs. Tehniskā ieviešana un atjaunošana paredzēta nākamajos eksperimentos.

## Pieņemšanas kritēriji

- [x] Izvērtēta priekšlikuma atbilstība visām uzvednē nosauktajām prasībām; pierakstīti nepieciešamie precizējumi.
- [x] Paskaidrotas vietnes failu, žurnālu un pārlūka izlases glabāšanas vietas.
- [x] Galvenie tehniskie apgalvojumi pārbaudīti dokumentācijā un salīdzināti ar stendu; pārbaudes robežas norādītas.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits salīdzināšanai | `c2a523967621d205d1bea0c6cb08c8b8b334a0fe` |
| Izvērtēšanas vide | Python 3.12.0, Windows PowerShell 5.1.19041.5369; tās nav Claude sarunas vides versijas |
| AI rīks un modelis | Claude; saskarnē Sonnet 5.5, Medium |
| Sarunas datums | 30.11.2026 pēc izpildītāja ieraksta |
| Izvērtējuma datums | 01.12.2026 |
| Pirmās atbildes piemērotība | Arhitektūras līmenī piemērota ar precizējumiem; skripta darbība nav pārbaudīta |
| Galvenie precizējumi | Darba mapes noteikšana, logs/ sagatavošana, Python un palaišanas kļūdu pārbaude, faktiskās vides prasības, bloķēta localStorage apstrāde |
| Pārbaudes materiāli | `evidence/1.PNG`, `evidence/verification.md` |
| Lēmums | Arhitektūras priekšlikums pieņemts ar precizējumiem; saglabāt esošo stendu. Piedāvātais skripts nav pārbaudīts šajā plānošanas eksperimentā |

## Secinājumi

Claude izveidoja prasībām atbilstošu kopējo arhitektūru bez obligāta mākoņpakalpojuma, datubāzes vai kontiem. Noderīga bija komponentu un datu plūsmas nodalīšana, izlases piesaiste pārlūkam un rezerves kopijas pārbaudes sadalījums integritātes, atjaunošanas un darbspējas līmeņos.

Atbilde nebija gatavs pārbaudīts ieviešanas risinājums. Palaišanas piemēram vajadzīga skaidra darba mape, priekšnosacījumu sagatavošana un kļūdu apstrāde. Papildus jāņem vērā pārlūka krātuves ierobežojumi un jānošķir parauga Python minimums no mūsu projekta prasībām.

AI palīdzēja strukturēt plānu, bet tehniskās detaļas bija jāpārbauda. Sākotnējā atbilde saglabāta bez labojumiem; piezīmes dokumentētas atsevišķi. Lai pabeigtu plānošanas piemēru, nav jāpārraksta jau gatavais stends vai jāizpilda visi AI piedāvātie turpmāko testu scenāriji.
