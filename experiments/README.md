# Eksperimentu plāns

Eksperimenti 01–06 ir veikti. 01 arhitektūras priekšlikums un 02 izvietošanas izvēle pieņemti ar dokumentētajiem precizējumiem. 03 labotais palaišanas skripts pieņemts pēc pārbaudēm, ieskaitot lietotāja Ctrl+C pārbaudi. Sākotnējais 03 AI skripts saglabāts atsevišķi. 04 alternatīvā konfigurācija pieņemta pēc palaišanas un pārbaudes komandu ceļu labošanas. 05 porta konflikta diagnoze un risinājums apstiprināti ar divām servera instancēm. 06 uzraudzības skripts pārbaudīts, apturot serveri un izmēģinot nepareizu marķieri un taimautu. 07 žurnāla analīze veikta: skaitīšana apstiprināta neatkarīgi, viena AI hipotēze atspēkota. 08–10 AI atbildes un skripti iegūti; faktisko pārbaudi Windows vidē izpilda ar `experiments\run-windows-checks.cmd`, kas saglabā izvadi katra eksperimenta `evidence/windows-checks.txt`.

| Nr. | Eksperiments | Statuss un pieņemtais lēmums |
| --- | --- | --- |
| 1 | [Infrastruktūras plānošana](01-planning/README.md) | Veikts; arhitektūras priekšlikums pieņemts ar precizējumiem |
| 2 | [Izvietošanas risinājuma izvēle](02-deployment-choice/README.md) | Veikts; Python izvēle pieņemta ar precizējumiem |
| 3 | [Palaišanas sagatavošana](03-startup/README.md) | Veikts; risinājums pieņemts pēc labojuma |
| 4 | [Konfigurācijas maiņa](04-configuration/README.md) | Veikts; konfigurācija pieņemta pēc komandu ceļu labošanas |
| 5 | [Aizņemta porta diagnostika](05-port-conflict/README.md) | Veikts; pārbaudīts klausītāja PID, abas instances darbojas uz dažādiem portiem |
| 6 | [Pieejamības uzraudzība](06-monitoring/README.md) | Veikts; pārbaudīta CSV izvade, stāvokļa maiņa un taimauts |
| 7 | [HTTP žurnāla analīze](07-log-analysis/README.md) | Veikts; skaitļi apstiprināti, AI cēloņa hipotēze atspēkota un labota |
| 8 | [Rezerves kopijas izveide](08-backup/README.md) | Sintakses kļūda atrasta Windows pārbaudē un labota; gaida atkārtotu pārbaudi |
| 9 | [Atjaunošana no rezerves kopijas](09-restore/README.md) | Gaida atkārtotu pārbaudi (atkarīgs no 08 arhīva) |
| 10 | [Veco žurnālu tīrīšana](10-log-cleanup/README.md) | Veikts; skripts pieņemts bez labojumiem, 13/13 pārbaudes |

Visiem piemēriem kopīgs stends: `lab/`. Eksperimenta plāns un faktiskā izpilde ir jāatšķir; sagatavots skripts vai testa ievads vēl nav iegūts AI rezultāts.

## Secība

1. Kopīgi iepazīt stendu un izpildīt pirmos izvēlētos piemērus.
2. Sadala atlikušos piemērus; lielākā daļa tehnisko uzdevumu neatkarīgi izmanto pamata stendu.
3. Atjaunošanas piemēru 09 izpilda pēc 08 rezerves kopijas iegūšanas.
4. Salīdzina rezultātus un tikai tad gatavo gala materiālus.
