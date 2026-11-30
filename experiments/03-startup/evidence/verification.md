# Palaišanas skripta pārbaude

## Izcelsme un pārbaudes robežas

- Claude atbildes izraksts: `../response.md`; skripta sākotnējais artefakts saglabāts kā `../solution.original.ps1`.
- `3.PNG` redzama uzvedne ar pievienotiem `server.py` un `server.json`, papildu norādes par skripta atrašanās vietu un **Sonnet 5.5**, **Medium** etiķete.
- Pārbaudes veiktas **01.12.2026 ar Codex palīdzību**, Windows PowerShell **5.1.19041.5369**, Python **3.12.0**. Sarunas datums atbildes izrakstā atstāts pēc izpildītāja ieraksta; ekrānuzņēmumā tas nav apstiprināts.
- Bāzes komits: `c2a523967621d205d1bea0c6cb08c8b8b334a0fe`. Pamata `lab/server.py`, konfigurācija un `lab/scripts` nav mainīti.

## Atrastā kļūda un labojums

Sākotnējais skripts ar faktiski strādājošu Python 3.12.0 atgrieza kodu **10** un paziņoja, ka Python kandidātu nevar palaist. Tas nenonāca līdz servera palaišanai.

Funkcija `Join-WinArgs` izmantoja parametru `$Args`, kas konfliktē ar PowerShell automātisko mainīgo `$args` (nosaukumi nav reģistrjutīgi). Rezultātā komandrindas argumenti netika sagatavoti, kā paredzēts. Microsoft dokumentē `$args` kā automātisku mainīgo; to nedrīkst izmantot kā parastu argumentu saraksta parametru šajā funkcijā.

Failā `solution.ps1` parametrs pārsaukts uz `$ArgumentsToQuote` un tā lietojums funkcijā mainīts atbilstoši. Pārējā skripta loģika nav mainīta. Sākotnējais fails un atbildes teksts saglabāti atsevišķi.

## Faktiskie rezultāti

Pilna izvade un komandas: `automated-checks.txt` un `automated-checks.json`. **11 no 11 automatizētajiem scenārijiem deva sagaidīto rezultātu.** Šajā skaitā ir arī paredzētās neveiksmes: tas nenozīmē, ka sākotnējais skripts darbojās.

| Pārbaude | Faktiskais rezultāts |
| --- | --- |
| Sākotnējais skripts ar strādājošu Python | Kods 10; reproducēta sākotnējā kļūda |
| Labots skripts, nav Python faila | Kods 10 ar kļūdas ziņu |
| Nav konfigurācijas | Kods 11 |
| Nederīgs JSON | Servera kods 1 nodots tālāk |
| Neatļauts host | Servera kods 1 nodots tālāk |
| Nederīgs ports | Servera kods 1 nodots tālāk |
| Trūkstoša vietnes sākumlapa | Servera kods 1 nodots tālāk |
| Reālais serveris kopijā ar atstarpēm, cita darba mape | Serveris saņēma pareizos ceļus un noraidīja speciāli nederīgo host; kods 1 |
| Trūkstošs server.py izolētā kopijā | Kods 11 |
| Sintētisks old-python.cmd, kas izvada 3 9 0 | Atpazīta 3.9.0 un noraidīta ar kodu 10; īsts Python 3.9 nav instalēts |
| Sintētisks serveris, kas beidzas ar kodu 23, kopijā ar atstarpēm un citā darba mapē | Saņemti pareizi argumenti; kods 23 saglabāts |
| Labotā skripta reāla palaišana uz 127.0.0.1:18303 | Sākumlapa atgrieza 200 un LAN Party tekstu; health.json saturēja service=isp-lab. Izvade: live-http.txt |

Pagaidu konfigurācijas un izolētā kopija atrodas tikai `lab/runtime/03-startup/` un netiek pievienotas Git. Sintētiskās versijas un iziešanas koda pārbaudes ir testa ievadi, nevis reāli citas Python versijas vai cita lietojumprogramma.

## Ctrl+C — apstiprināts lietotāja terminālī

Sākotnējā automatizētā signāla pārbaude neļāva apstiprināt normālu apstāšanos, tāpēc rezultāts tobrīd bija nepilnīgs. Saglabātais `ctrl-c-event.json` raksturo tikai šo agrāko mēģinājumu.

Pēc tam lietotājs savā PowerShell logā palaida **solution.ps1** ar konfigurāciju portam **18303**. Viņš apstiprināja atvērtu vietni un iesniedza izvadi: `GET / 200`, pēc apturēšanas `Server stopped.`, atgriezts termināļa uzaicinājums un `$LASTEXITCODE` vērtība **0**. Atsevišķs Codex HTTP pieprasījums pēc apturēšanas beidzās ar `Unable to connect to the remote server`.

Pierādījumi un izcelsme: `manual-console.txt`, `manual-checks.md`. Tas ir lietotāja iesniegts teksta izraksts, nevis izdomāts vai automatizēti ierakstīts Ctrl+C notikums. Iepriekšējais start.cmd uz 8080 nav izmantots kā šī skripta apstāšanās pierādījums.

Papildus palaists nemainītais serveris ar visu īsto vietni kopijā `checkout with spaces`, atrodoties citā darba mapē. Ports 18304 atgrieza HTTP 200, LAN Party saturu un pareizo health marķieri. Izvade: `spaced-checkout-http.txt`. Šis atsevišķais testa process pēc pārbaudes apturēts piespiedu kārtā; Ctrl+C pierādījums ir lietotāja palaišana uz 18303.

## Secinājums

AI skripts nedarbojās ar pirmo mēģinājumu. Cilvēka/izstrādes pārbaude atklāja PowerShell mainīgā nosaukuma konfliktu. Pēc lokāla labojuma reālais serveris sāk darboties un negatīvie scenāriji nodod sagaidāmos kodus. **Statuss: veikts; risinājums pieņemts pēc labojuma.** Pieņemts pārbaudītais `solution.ps1`; sākotnējais AI skripts bez labojuma lietošanai nav pieņemts. Ctrl+C apstiprināts lietotāja terminālī, un pēc apturēšanas HTTP piekļuve vairs neizdodas.

Avots automātiskā mainīgā skaidrojumam: [Microsoft PowerShell: about_Automatic_Variables](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_automatic_variables?view=powershell-5.1). Testu rezultāti balstīti saglabātajā faktiskajā izvadē, nevis dokumentācijas pieņēmumos.

## Atkārtota pārbaude pirms komita

01.12.2026 pārbaude atkārtota ar repozitorijā iekļauto `../verify.py`: **14/14** sagaidīti iznākumi. Pilna atskaite: `recheck-results.json`. Rīks darbojas svaigā izolētā mapē un pats izveido ievaddatus; nav atkarīgs no autora `.work` mapes vai iepriekšējām runtime kopijām.

Atkārtoti izpildīti arī kopīgā servera 14 unittest testi — visi veiksmīgi. Atkārtotā HTTP pārbaude izmanto nemainīto servera implementāciju un īstās vietnes kopiju ar testa apturēšanas taimeri, tāpēc tā nav atkārtota manuāla Ctrl+C pārbaude. Lietotāja faktiskais Ctrl+C rezultāts saglabāts `manual-console.txt`.
