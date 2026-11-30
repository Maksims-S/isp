# Izvietošanas variantu salīdzinājuma izvērtējums

## Materiāli un pārbaudes robežas

- Prasības un nosūtītais teksts: `../prompt.md`; tā saturs salīdzināts ar ekrānuzņēmumā redzamo uzvedni.
- Sākotnējā atbilde: `../response.md`.
- Pierādījums: `2.PNG` — redzama uzvedne, atbildes sākums un **Claude Sonnet 5.5**, režīms **Medium**. Modelis fiksēts pēc saskarnes etiķetes.
- Sarunas datums: **30.11.2026** pēc izpildītāja ieraksta; ekrānuzņēmums pats datumu neapstiprina.
- Izvērtējums sagatavots **01.12.2026 ar Codex palīdzību**: veikta dokumentācijas pārbaude un salīdzinājums ar esošā projekta prasībām.
- Stenda bāzes komits salīdzināšanai: `c2a523967621d205d1bea0c6cb08c8b8b334a0fe`.

Šis ir risinājuma izvēles eksperiments, nevis trīs platformu veiktspējas tests. Linux VM un Docker nav instalēti vai palaisti šī eksperimenta ietvaros. Nav mērīts instalēšanas ilgums, RAM, CPU vai vietnes ātrums. Claude piedāvātais `start.cmd` nav izpildīts un neaizstāj projekta esošo palaišanas skriptu. Dalībnieku datoros instalētā programmatūra nav inventarizēta.

## Atbilstība uzdevumam

| Kritērijs | Novērojums atbildē | Vērtējums |
| --- | --- | --- |
| Trīs konkrētie varianti | Python HTTP serveris, Linux VM, Docker konteiners | Izpildīts. |
| Vienādi salīdzināšanas kritēriji | Sarežģītība, atkarības, izolācija, atkārtojamība un ierobežojumi; papildus ports un žurnāli | Izpildīts; tabula ļauj salīdzināt tos pašus aspektus. |
| Windows un lokāls stends 2–3 datoros | Ieteikums balstīts uz statisku vietni, vietējo palaišanu un nelielu dalībnieku skaitu | Atbilst prasībām. |
| Neizdomāt instalētu Docker/WSL | Atbilde sākas ar piesardzīgu pieņēmumu, ka instalācija nav apstiprināta | Neapgalvo, ka rīki jau ir datoros. Precīzāk rakstīt “instalācijas statuss nav zināms”, nevis uzskatīt neesamību par faktu. |
| Izvēlēts viens variants | Ieteikts Python `http.server` | Izpildīts. |
| Pamatoti kompromisi | Mazāk sagatavošanas, bet nav atsevišķas VM/konteinera robežas un atkārtojamība atkarīga no konfigurācijas | Pamatojums piemērots šim uzdevumam, ņemot vērā zemāk minētos precizējumus. |
| Pārbaudīti svarīgie apgalvojumi | Atbilde pati avotus nenorāda; dokumentācija pārbaudīta izvērtēšanas laikā | Izpildīts pēc izvērtēšanas; sākotnējā atbildē atrastas pārāk kategoriskas frāzes. |

## Dokumentācijā pārbaudītie precizējumi

### 1. Docker Desktop un administratora tiesības

Atbildē admina tiesības minētas kā vispārīga Docker prasība. Docker pašreizējā Windows instrukcija izšķir **per-user** instalāciju, kurai instalēšanai/atjaunināšanai nav vajadzīgs administrators, un **all-users** instalāciju, kurai tas ir vajadzīgs. Sākotnējā WSL 2 ieslēgšana var prasīt paaugstinātas tiesības. Tādēļ prasība ir atkarīga no instalēšanas režīma un jau sagatavotās vides, nevis vienmēr vienāda.

Tas samazina viena AI argumenta kategoriskumu, bet nemaina faktu, ka Docker mūsu uzdevumam pievienotu papildu komponentu sagatavošanu. Visu dalībnieku faktiskā vide vēl jāpārbauda.

### 2. Python iespējas ir atkarīgas no versijas

Apgalvojums “nav HTTPS” visām Python versijām ir pārāk plašs: standarta bibliotēkā kopš **3.14** ir `HTTPSServer` un TLS CLI parametri. Dokumentēta arī `If-Modified-Since` apstrāde ar atbildi `304`; frāze par pilnīgu kešošanas iespēju neesamību jāsašaurina. Python joprojām neiesaka `http.server` produkcijai.

Mūsu stends izmanto lokālu HTTP, pielāgotu apstrādātāju un Python 3.10+ prasību. Tāpēc šī precizēšana neprasa ieslēgt TLS vai mainīt projekta arhitektūru. Atbildes norāde uz Python 3.7 skaidro `--directory` ieviešanu, nevis mūsu projekta atbalstīto minimumu.

### 3. Tēla tags nav tas pats, kas digest

AI apvieno “fiksēts tags (vai digest)” kā līdzvērtīgu vienādas vides garantiju. Dokumentācija atšķir maināmus tagus no nemainīga satura identifikatora **digest**. Atkārtojamības precīzākam fiksējumam jānorāda digest un arī būtiskā konfigurācija; pat tas nenozīmē, ka visi datori būs identiski pēc resursiem vai tīkla apstākļiem.

### 4. Izolācijas formulējumi

“Python izolācijas nav” šeit nozīmē, ka nav papildus VM/konteinera izolācijas. Process joprojām darbojas operētājsistēmas lietotāja tiesību robežās. Konteiners ir izolēts process ar savu vidi, nevis vispārīga drošības garantija. Mūsu uzdevumā pietiekamu izvēli pamato ierobežotais lokālā stenda mērķis, nevis apgalvojums, ka Python nodrošina tādu pašu izolāciju kā VM.

### 5. Hyper-V un pārējo salīdzinājumu robežas

Microsoft apstiprina, ka Hyper-V lomu nevar instalēt Windows Home. Taču visas VM vienmēr prasītu porta pārsūtīšanu vai būtu vienādi lēnas nevar secināt bez konkrēta tīkla režīma un vides. Tabulas “zema/vidēja/augsta” ir AI kvalitatīvs vērtējums šī uzdevuma apstākļiem, nevis iegūti mērījumi vai universāls platformu reitings.

### 6. Pievienotais palaišanas paraugs

Paraugs ir atsevišķs `.cmd` variants ar relatīvu `site` un `logs` mapi. Mūsu projektā vietne ir `lab/site`, bet ports un vietnes sakne tiek lasīta no JSON. Tas ir struktūras pieņēmums, nevis automātiski kļūda neatkarīgā priekšlikumā. Paraugu nedrīkst vienkārši uzrakstīt pāri esošajam `start.cmd`.

Arī apgalvojums par garantēti “tīru ASCII” žurnālu nav šeit pārbaudīts: redirekcija pati nenosaka, kādas rakstzīmes un kādā kodējumā izvada process. Šo pieņēmumu nevajag pārņemt kā pierādītu faktu. Faktisko palaišanu un kļūdu apstrādi pārbaudīsim tehniskajā eksperimentā 03.

## Pieņemtais lēmums

**Lēmums: Python izvēle pieņemta ar precizējumiem. Šim kopīgajam stendam saglabāt Python standarta bibliotēkas serveri un PowerShell.** Izvēle atbilst lokālai statiskai vietnei, porta konfigurācijai un HTTP žurnāliem, neprasot Linux viesoperētājsistēmu vai konteineru pārvaldību. Mūsu serverī jau ir JSONL žurnāls un konfigurācijas pārbaude.

Docker un Linux VM paliek derīgas alternatīvas citām prasībām; šis eksperiments nepierāda, ka tās ir vispārīgi sliktākas. Pieņemam mazāku vides izolāciju un nepieciešamību dokumentēt Python versiju un palaišanas konfigurāciju. Eksperiments veikts; Python izvēle pieņemta **ar precizējumiem**. Dokumentētās AI apgalvojumu kļūdas saglabātas izvērtējumā.

## Avoti

- [Python `http.server`](https://docs.python.org/3/library/http.server.html) — versiju iespējas un moduļa ierobežojumi.
- [Docker Desktop Windows instalācija](https://docs.docker.com/desktop/setup/install/windows-install/) — instalēšanas režīmi, tiesības un sistēmas sagatavošana.
- [Docker: kas ir konteiners](https://docs.docker.com/learn/content/what-is-a-container/) — izolēts process un konteinera vide.
- [Docker: image digests](https://docs.docker.com/dhi/explore/security-concepts/digests/) — taga un digest atšķirība.
- [Microsoft: Hyper-V instalēšana](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/Install-Hyper-V) — Windows izdevumu ierobežojumi.
