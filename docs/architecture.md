# Stenda arhitektūra

## Mērķis

LAN Party ir spēļu kluba katalogs, kuru administrators uztur lokālā Windows vidē. Apmeklētājs var meklēt spēles, filtrēt tās pēc žanra, atvērt aprakstus un izveidot personīgu izlasi. Šis ir viens kopīgs stends visiem eksperimentiem.

## Komponenti

```text
Pārlūks
  │ HTTP uz 127.0.0.1:8080
  ▼
Python server.py ─── lasa config/server.json
  ├── izsniedz tikai konfigurētās vietnes failus
  └── ieraksta HTTP pieprasījumus runtime/logs/access.jsonl

lab/site/                          Pārlūka localStorage
  ├── index.html                   └── personīgā spēļu izlase
  ├── health.json
  └── assets/ (CSS, JS, attēli, fonti)
```

- **Vietne:** HTML, CSS, pārlūka JavaScript. Nav būvēšanas soļa vai npm atkarību.
- **Serveris:** Python 3.10+ standarta bibliotēka, `ThreadingHTTPServer` un `SimpleHTTPRequestHandler`. Neliels paplašinājums konfigurācijas pārbaudei un JSONL žurnālam.
- **Vadība:** Windows PowerShell 5.1+; `start.cmd` sāk serveri priekšplānā, `check.cmd` veic vienreizēju pieejamības pārbaudi. Apturēšana ar `Ctrl+C`.
- **Konfigurācija:** `host`, `port`, `site_root`; relatīvais vietnes ceļš tiek rēķināts no `lab/`, nevis termināļa pašreizējās mapes.
- **Dati:** katalogs ir JavaScript failā; izlase glabājas tikai konkrētā pārlūka izcelsmē. Mainot portu, pārlūkam ir cita izcelsme un atsevišķa izlase.
- **Žurnāli:** viens JSON objekts katrā rindā; UTC laiks, klienta adrese, metode, ceļš un HTTP statuss. Žurnāls ir īstu pieprasījumu rezultāts.

## Robežas

AI izmantojam atsevišķā sarunā; pārlūks nesūta AI pieprasījumus. Pēc aktīvu lejupielādes izstrādes laikā stenda darbībai internets nav vajadzīgs.

Serveris pieņem tikai `127.0.0.1`, portu 1024–65535 un vietnes sakni zem `lab/site` vai `lab/runtime/sites`. Kļūdaina konfigurācija un aizņemts ports beidz procesu ar kodu 1. Direktoriju saraksti netiek publicēti; ceļi ārpus vietnes saknes netiek izsniegti. Šis ir mācību HTTP serveris lokālam stendam, nevis publiskas vietnes izvietošanas risinājums.

`health.json` ir statisks satura marķieris. Pārbaudes skripts pieprasa arī sākumlapu; tas nav atsevišķs veselības API vai resursu monitors.

## Eksperimentu izolēšana

Pamata vietne un serveris atrodas tikai `lab/`. Eksperimentu mapēs glabā uzdevumu, uzvednes, atbildes, vēlāk izveidotos risinājumus un pierādījumus. Eksperimenta sākumā fiksē Git komita identifikatoru un Python/PowerShell versiju.

Pagaidu konfigurācijas, testa vietnes, arhīvus un atjaunotos failus veido `lab/runtime/`. Šī mape netiek pievienota Git. Kļūdu scenārijos bojā kopiju; atjaunošanu un tīrīšanu nepārbauda uz vienīgās darba kopijas. Vajadzīgos pierādījumus apzināti pārkopē attiecīgā eksperimenta `evidence/` mapē.

`start.cmd`, `check.cmd` un `server.py` ir sagatavota infrastruktūra, nevis jau izpildītu AI eksperimentu rezultāti. Eksperimentos jāsaglabā jaunās sarunas un faktiskās pārbaudes.

## Kopdarbs

Katram dalībniekam sava repozitorija kopija un lokāls serveris. Atlikušos scenārijus sadala starp 2–3 cilvēkiem; prezentācijas sagatavošanu var uzticēt vienam dalībniekam pēc rezultātu iegūšanas. Konkrēti izpildītāji pagaidām nav piešķirti.

Pirms kopējo `lab/` failu mainīšanas vienojas par izmaiņu. Atsevišķu eksperimentu pierādījumus var pievienot neatkarīgi. Nekādus rezultātus neatzīmē kā iegūtus, kamēr eksperiments nav faktiski veikts.
