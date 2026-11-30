# Stenda pārbaude

Šeit aprakstīta izstrādes pārbaude. Tā neaizstāj 10 plānotos AI eksperimentus un nav to pierādījumi.

## Veiktās pārbaudes

- **14 servera testi:** derīga konfigurācija, UTF-8 BOM, nederīga konfigurācijas struktūra, nederīgi porti, nepieļaujama adrese/vietnes sakne, trūkstoša sākumlapa, vietnes kopija, HTTP 200/404, HEAD, JSON, aizliegti direktoriju saraksti, reāla pieprasījuma JSONL ieraksts un atteikums otram klausītājam tajā pašā portā.
- **14 DOM un struktūras pārbaudes ar jsdom:** kataloga saturs, žanri, meklēšana, tukšs rezultāts, atiestatīšana, URL parametri, saglabāšana/noņemšana, izlases atjaunošana, bloķēta/bojāta krātuve, dialoga datu aizpilde, fokusa rezerves mērķis, teksta droša ievietošana, lokālie aktīvi un visu 10 eksperimentu mapju sastāvs.
- JavaScript sintakses un PowerShell skriptu sintakses pārbaude.
- Faktiska `start.cmd` un `check.cmd` palaišana uz Windows; sākumlapa un marķieris atgrieza veiksmīgu rezultātu.
- Palaišana no citas darba mapes, ar norādītu Python ceļu, alternatīvu portu un konfigurācijas faila ceļu ar atstarpēm.
- Apturētam papildu serverim `check.cmd` atgrieza `FAIL` un kodu 1.

Pārbaudīts ar Python 3.12 un Windows PowerShell. Pārlūka loģikas pārbaudes veiktas ar pagaidu izstrādes rīkiem ārpus projekta izpildes atkarībām; stenda lietotājiem Node.js vai jsdom nav jāinstalē.

## Atkārtojama servera testu komanda

No repozitorija saknes, izmantojot savā datorā pieejamo Python 3.10+:

```powershell
python -m unittest discover -s lab/tests -v
```

Ja Python nav PATH, komandas sākumā norāda pilnu izpildāmā faila ceļu.

## Pārbaudes robežas

Izstrādes vidē nebija pievienota vadāma pārlūka. Ekrānuzņēmumi, faktiskais vizuālais izkārtojums, native dialoga tastatūras darbība, 200% tālummaiņa un ekrānlasītājs nav pārbaudīti. DOM pārbaudēs dialoga atvēršana bija aizvietota ar testa funkciju; tā nav pārlūka fokusa vai renderēšanas pārbaude.

Pirms aizstāvēšanas izpildīt [dizaina aprakstā](design.md) norādīto manuālo pārbaudi Windows pārlūkā.
