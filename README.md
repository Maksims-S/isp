# ISP — mākslīgā intelekta pielietojums IT sistēmu pārvaldībā

Grupu darbs kursā ISP. Tēma Nr. 2: **Mākslīgā intelekta, piemēram, ChatGPT pielietojums IT sistēmu pārvaldībā**.

Jāizvērtē esošās AI sistēmas un jāparāda, kā tās var izmantot ikdienas IT pārvaldības darbu veikšanai.

## Teorētiskā daļa

Jāatbild vismaz uz visiem sešiem tēmas pamatjautājumiem:

1. Kādas AI sistēmas var izmantot IT pārvaldībā? Piemēram, ChatGPT, Bard, Grok u.c.
2. Kā ikdienā šādas sistēmas var izmantot IT administrators?
3. Kādi ir šādu sistēmu plusi un mīnusi?
4. Kādi drošības riski ir saistīti ar AI pielietošanu IT pārvaldības uzdevumu risināšanai?
5. Kāda veida IT sistēmu informāciju ir iespējams analizēt ar AI rīkiem?
6. Miniet piemērus, kur IT pārvaldības sistēmā jau ir integrētas AI tehnoloģijas.

Teorētisko daļu var papildināt ar citu svarīgu informāciju par tēmu.

## Praktiskā daļa

**Jānodemonstrē vismaz 10 piemēri, kā AI rīkus var pielietot IT sistēmu pārvaldībā.** Uzdevumā minētie virzieni:

- plānošana;
- izvēle;
- ieviešana;
- konfigurēšana;
- uzturēšana;
- kļūdu labošana.

Atskaitē jāiekļauj praktiskās daļas demonstrāciju apraksts. Ar ideju uzskaitījumu vien nepietiek — jāparāda AI pielietojums.

Ieteicamais katra piemēra dokumentēšanas veids (mūsu darba formāts, nevis atsevišķa pasniedzēja prasība):

1. Uzdevums un sākotnējie dati.
2. Izmantotais AI rīks un uzvedne.
3. AI atbilde vai iegūtais skripts/konfigurācija.
4. Rezultāta pārbaude un nepieciešamie labojumi.
5. Gala rezultāts ar pierādījumiem: komandu izvade, ekrānuzņēmums vai cits pārbaudāms rezultāts.

Sagatavots [10 eksperimentu plāns](experiments/README.md). Katrā mapē ir `README.md`, `prompt.md`, `response.md` un `evidence/`. Visi 10 eksperimenti ir veikti. Arhitektūras priekšlikums un Python izvēle pieņemti ar precizējumiem. Palaišanas skripts un alternatīvā konfigurācija pieņemti pēc labojumiem un pārbaudēm. Porta konflikta diagnoze apstiprināta, vienlaikus palaižot servera instances uz diviem portiem. Pieejamības uzraudzība pārbaudīta darbības, apturēšanas, nepareiza marķiera un taimauta scenārijos. Žurnāla analīzē AI skaitīšana apstiprināta, bet cēloņa hipotēze atspēkota. Rezerves kopijas skriptā Windows pārbaude atklāja sintakses kļūdu; atjaunošana un žurnālu tīrīšana darbojās ar pirmo atbildi.

## Sagatavojamie un iesniedzamie materiāli

- **Atskaite PDF formātā vismaz 6 lappušu apjomā**, ietverot teoriju un praktisko demonstrāciju aprakstu.
- **PowerPoint prezentācija 10 minūtēm:** 3 minūtes teorētiskajai daļai un 7 minūtes praktiskajam veikumam.
- Darbā **precīzi jānorāda katra grupas biedra ieguldījums**.
- **Abi faili jāiesniedz ORTUS.** Augšupielādi veic **visi grupas biedri**.

Prezentēt var viens vai vairāki grupas dalībnieki. Saskaņā ar detalizētajiem nosacījumiem grupā var būt 2–3 studenti.

2. tēmas prasībās nav noteikta obligāta savas lietotnes izstrāde, GitHub izmantošana, konkrēta operētājsistēma, obligāta virtuālā mašīna vai pirmkoda iesniegšana. Šis repozitorijs tiek izmantots kopdarbam.

## Kopīgais stends — LAN Party

Spēļu kluba vietne ar katalogu, meklēšanu, žanru filtriem, spēļu aprakstiem un personīgu izlasi šajā pārlūkā. Vietne ir administratora eksperimentu objekts; AI rīku izmantojam atsevišķā sarunā.

**Tehnoloģijas:** Python 3.10+ standarta bibliotēka, Windows PowerShell 5.1+, HTML, CSS un pārlūka JavaScript. Attēli un Poppins fonts ir iekļauti repozitorijā.

### Palaišana Windows vidē

1. Uzstādīt Python 3.10 vai jaunāku versiju, ja tā vēl nav datorā.
2. Atvērt PowerShell repozitorija mapē un palaist:

   ```powershell
   .\start.cmd
   ```

3. Pārlūkā atvērt **http://127.0.0.1:8080**.
4. Otrā terminālī pārbaudīt stendu:

   ```powershell
   .\check.cmd
   ```

Serveri aptur ar **Ctrl+C** tā terminālī. Ja Python nav automātiski atrasts:

```powershell
.\start.cmd -PythonPath "C:\ceļš\uz\python.exe"
```

`start.cmd` un `check.cmd` palaiž tikai attiecīgo projekta PowerShell skriptu ar izpildes politiku šī procesa ietvaros; sistēmas politiku tie nemaina. Atkarības nav jāinstalē ar pip.

### Konfigurācija un darba faili

`lab/config/server.json` nosaka adresi, portu un vietnes sakni. Alternatīvu konfigurāciju var norādīt ar `-ConfigPath` gan palaišanai, gan pārbaudei. Relatīvais `site_root` tiek rēķināts no `lab/`.

HTTP pieprasījumu žurnāls rodas `lab/runtime/logs/access.jsonl`. Pagaidu vietnes, konfigurācijas, arhīvus un atjaunotos failus glabā `lab/runtime/`; šī mape ir izslēgta no Git. Eksperimenta pierādījumus saglabā attiecīgajā `evidence/` mapē.

```text
lab/              Kopīgā vietne, konfigurācija, serveris un skripti
experiments/      10 atsevišķu eksperimentu sagataves un pierādījumi
docs/             Arhitektūras un dizaina apraksts
start.cmd         Servera palaišana
check.cmd         Vienreizēja pieejamības pārbaude
```

Detalizēti: [arhitektūra](docs/architecture.md), [dizains](docs/design.md), [eksperimenti](experiments/README.md).

Izstrādes pārbaudes un to robežas: [stenda pārbaude](docs/verification.md).

Teorētiskā daļa: [docs/theory.md](docs/theory.md). Atskaite un prezentācija: [deliverables/](deliverables/).
