# 03. Palaišanas sagatavošana

**Statuss:** veikts; risinājums pieņemts pēc labojuma.

**Pieņemtais lēmums:** pieņemt pārbaudīto `solution.ps1`, kurā izlabots PowerShell parametra nosaukuma konflikts. Sākotnējais AI variants nedarbojās un nav pieņemts lietošanai bez labojuma; tas saglabāts `solution.original.ps1`. Kopīgā stenda palaidējs netiek aizstāts.

**Sarunas izpildītājs:** vēl jānorāda faktiskais grupas dalībnieks. Pārbaudes un lokālais labojums veikti ar Codex palīdzību.

## Mērķis

Pārbaudīt AI sagatavotu Windows PowerShell 5.1 skriptu vietnes sākotnējai pārbaudei un palaišanai, nemainot kopīgā stenda kodu.

## Materiāli

- [prompt.md](prompt.md) — nosūtītais teksts, saskaņots ar ekrānuzņēmumu; Claude pievienoti server.py un server.json.
- [response.md](response.md) — sākotnējais Claude atbildes izraksts.
- [solution.original.ps1](solution.original.ps1) — sākotnējais AI skripts pirms labojuma.
- [solution.ps1](solution.ps1) — variants ar izlabotu argumentu saraksta parametra nosaukumu.
- [evidence/3.PNG](evidence/3.PNG) — sarunas sākums, pielikumi, Sonnet 5.5 un Medium etiķete.
- [evidence/verification.md](evidence/verification.md) — kļūda, labojums, testi un pārbaudes robežas.
- [evidence/automated-checks.txt](evidence/automated-checks.txt) un JSON — 11 scenāriju faktiskā izvade.
- [evidence/live-http.txt](evidence/live-http.txt) — īstās vietnes HTTP pārbaude.
- [evidence/spaced-checkout-http.txt](evidence/spaced-checkout-http.txt) — īstā servera un vietnes palaišana kopijā ar atstarpēm no citas darba mapes.
- [evidence/manual-checks.md](evidence/manual-checks.md) un [manual-console.txt](evidence/manual-console.txt) — lietotāja Ctrl+C pārbaude un HTTP nepieejamības pārbaude pēc apturēšanas.

## Kā atkārtot pārbaudi citā datorā

No repozitorija saknes ar Python 3.10+:

```powershell
python .\experiments\03-startup\verify.py
```

Ja Python nav PATH, norādi pilnu python.exe ceļu. Rīks pats izveido svaigus testa failus zem `lab/runtime/03-startup/`, saglabā JSON atskaiti un beigās izdrukā tās atrašanās vietu. Iepriekšējo pārbaudes rezultātu tas nepārraksta. Testiem vajadzīgs tikai Python un Windows PowerShell; kopīgā stenda faili netiek mainīti.

Atkārtotajā pārbaudē izpildās 14 scenāriji: sākotnējā kļūda, trūkstoši faili/Python, nederīga konfigurācija, ceļi ar atstarpēm, cita darba mape, sintētiska versija un iziešanas kods, kā arī īstās vietnes HTTP palaišana un apturēšana izolētā kopijā. HTTP testa kopijai pievienots tikai automātisks apturēšanas taimeris; tas nav Ctrl+C tests. Manuālā Ctrl+C pārbaude fiksēta atsevišķi.

Atkārtotās pārbaudes rezultāts: **14/14**, [evidence/recheck-results.json](evidence/recheck-results.json).

## Pieņemšanas kritēriji

- [x] Pēc labojuma skripts sāk serveri un sākumlapa atgriež 200 ar LAN Party tekstu.
- [x] Pēc labojuma darbojas no citas darba mapes un kopijā ar atstarpēm ceļā.
- [x] Trūkstošs fails/Python rada saprotamu kļūdu un neveiksmes kodu.
- [x] Lietotāja PowerShell logā Ctrl+C aptur serveri, atgriež kodu 0; pēc apturēšanas HTTP savienojums ar portu vairs neizdodas.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda bāzes komits | c2a523967621d205d1bea0c6cb08c8b8b334a0fe |
| Pārbaudes vide | Windows PowerShell 5.1.19041.5369; Python 3.12.0 |
| AI rīks/modelis | Claude; saskarnē Sonnet 5.5, Medium |
| Sarunas datums | 30.11.2026 pēc izpildītāja ieraksta; ekrānuzņēmums datumu neapstiprina |
| Faktisko pārbaužu datums | 01.12.2026 |
| Darbojās ar pirmo atbildi? | Nē — sākotnējais skripts noraidīja strādājošu Python ar kodu 10 |
| Lēmums | Risinājums pieņemts pēc labojuma: pārbaudītais solution.ps1 der eksperimenta prasībām; sākotnējais variants saglabāts kā kļūdas pierādījums |
| Labojums | Join-WinArgs parametrs $Args pārsaukts uz $ArgumentsToQuote; sākotnējais fails saglabāts |
| Automatizētie scenāriji | 11/11 sagaidīti iznākumi, tostarp paredzētas kļūdas un skaidri marķēti sintētiski ievadi |
| Reālais serveris | HTTP 200, LAN Party un health marķieris portā 18303 |
| Kopija ar atstarpēm | HTTP 200 un marķieri portā 18304, palaists no citas darba mapes |
| Ctrl+C | Lietotāja izvadē Server stopped. un kods 0; pēc tam HTTP savienojums ar 18303 neizdodas |

## Secinājumi

Claude izveidoja detalizētu skriptu, tomēr tas nedarbojās ar pirmo mēģinājumu. Reāla pārbaude atklāja konfliktu ar PowerShell automātisko mainīgo $args; pēc lokāla pārsaukšanas labojuma serveris sāka darboties.

Pārbaudīta sākumlapas pieejamība, ceļi ar atstarpēm, cita darba mape un kļūdu kodu nodošana. Vecas Python versijas pārbaude veikta ar sintētisku wrapper, nevis instalētu Python 3.9. Kopīgais stends nav mainīts; pārbaudes izmanto atsevišķus portus un kopijas lab/runtime/03-startup/.

Lietotājs apstiprināja priekšplāna palaišanu savā terminālī, vietnes atvēršanu un servera apturēšanu ar kodu 0. Pēc tam atsevišķs HTTP pieprasījums vairs neizdevās. Pieņemšanas kritēriji izpildīti; eksperiments veikts un labotais risinājums pieņemts pēc dokumentētā labojuma. Tas nepārvērš sākotnējo AI variantu par veiksmīgu: sākotnējā kļūda un skripts ir saglabāti.
