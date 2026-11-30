# 02. Izvietošanas risinājuma izvēle

**Statuss:** veikts; Python izvēle pieņemta ar precizējumiem.

**Pieņemtais lēmums:** lokālajam stendam saglabāt Python/PowerShell risinājumu. AI ieteikums pieņemts pēc tehnisko vispārinājumu precizēšanas; Docker un Linux VM šī stenda pašreizējām prasībām neieviešam.

**Sarunas izpildītājs:** vēl jānorāda faktiskais grupas dalībnieks. Izvērtējuma dokumentēšanā izmantota Codex palīdzība.

## Mērķis

Salīdzināt Python HTTP serveri, Linux virtuālo mašīnu un Docker konteineru vienam lokālam Windows stendam un pieņemt pamatotu izvietošanas lēmumu.

## Faktiski izmantotie materiāli

- [prompt.md](prompt.md) — saglabātā uzvedne ar vienādiem salīdzināšanas kritērijiem.
- [response.md](response.md) — pilns sākotnējais Claude atbildes teksts bez labojumiem.
- [evidence/2.PNG](evidence/2.PNG) — uzvedne, atbildes sākums un saskarnes etiķete **Sonnet 5.5**, režīms **Medium**.
- [evidence/verification.md](evidence/verification.md) — prasību vērtējums, dokumentācijas pārbaude, precizējumi un izvēles pamatojums.

## Veiktā pārbaude

Izlasīta Claude atbilde, pārbaudīts ekrānuzņēmums un galvenie tehniskie apgalvojumi salīdzināti ar Python, Docker un Microsoft dokumentāciju. Izvērtējums sagatavots ar Codex palīdzību.

Linux VM un Docker šajā eksperimentā nav uzstādīti vai palaisti. Nav iegūti veiktspējas mērījumi un nav izpildīts atbildes palaišanas paraugs. Salīdzinājums ir dokumentācijā balstīts izvēles pamatojums; visu trīs variantu praktiska ieviešana šim uzdevumam nav vajadzīga.

## Pieņemšanas kritēriji

- [x] Visi trīs varianti salīdzināti pēc vienādiem kritērijiem.
- [x] Dalībnieku datoros instalētie rīki nav pieņemti kā pārbaudīts fakts; to statuss nav zināms.
- [x] Izvēlētais risinājums pamatots; svarīgie apgalvojumi pārbaudīti un kļūdainie vispārinājumi dokumentēti.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda bāzes komits salīdzināšanai | `c2a523967621d205d1bea0c6cb08c8b8b334a0fe` |
| AI rīks un modelis | Claude; saskarnē Sonnet 5.5, Medium |
| Sarunas datums | 30.11.2026 pēc izpildītāja ieraksta; ekrānuzņēmums datumu neapstiprina |
| Izvērtējuma datums | 01.12.2026 |
| Pirmās atbildes piemērotība | Satur prasīto salīdzinājumu un izvēli; tehniskie vispārinājumi jāprecizē |
| Būtiskie precizējumi | Docker instalācijas tiesības, Python versiju iespējas, taga/digest atšķirība, izolācijas robežas un neizmērītie kvalitatīvie vērtējumi |
| Pārbaudes materiāli | `evidence/2.PNG`, `evidence/verification.md` un tajā norādītā oficiālā dokumentācija |
| Lēmums | Python izvēle pieņemta ar precizējumiem; saglabāt Python/PowerShell risinājumu lokālajam stendam |
| Praktiskā ieviešana | Šajā izvēles eksperimentā nav veikta; turpinājums tehniskajos eksperimentos |

## Secinājumi

Claude salīdzināja visus trīs variantus un izvēlējās mūsu lokālajai statiskajai vietnei piemērotu vienkāršu risinājumu. Tabula palīdzēja skaidri apspriest atkarības, atkārtojamību un izolācijas kompromisus. Izvēle neprasa mainīt jau sagatavoto stendu.

Dokumentācijas pārbaude atklāja, ka atsevišķi apgalvojumi bija pārāk kategoriski: Docker administratora tiesības ir atkarīgas no instalācijas režīma, Python iespējas no versijas, bet attēla tags nav līdzvērtīgs nemainīgam digest. Šie precizējumi nemaina mūsu izvēli, bet ir svarīgi korektam pamatojumam.

AI atbilde bija noderīga lēmuma strukturēšanai, taču tā neaizstāja tehnisko apgalvojumu pārbaudi. Sākotnējā atbilde saglabāta atsevišķi no izvērtējuma. Šis eksperiments nepierāda, ka Python vienmēr ir labāks par VM vai Docker; tas pamato izvēli mūsu nosauktajiem ierobežojumiem.
