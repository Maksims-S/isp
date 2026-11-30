# AI atbilde

**Statuss:** atbilde iegūta un izvērtēta; Python izvēle pieņemta ar precizējumiem.

**Mūsu pieņemtais lēmums:** Python izvēle pieņemta ar precizējumiem; saglabāt Python/PowerShell risinājumu šim lokālajam stendam.

- AI rīks: Claude
- Modelis (saskarnē): Sonnet 5.5; režīms Medium. Apstiprināts ekrānuzņēmumā `evidence/2.PNG`.
- Izpildes datums: 30.11.2026

## Sākotnējā atbilde

Zemāk saglabāts sākotnējais Claude atbildes teksts bez labojumiem. Izvērtējums: [evidence/verification.md](evidence/verification.md).

# Lokālā stenda varianti: Python, Linux VM, Docker

Pieņēmums: nevienā datorā Python, Docker vai WSL nav uzstādīts, kamēr tas nav pārbaudīts.

| Kritērijs | Python `http.server` | Linux VM (Hyper-V / VirtualBox) | Docker konteiners |
|---|---|---|---|
| **Iestatīšanas sarežģītība** | Zema. Ja Python ir, viena komanda; ja nav, jāuzstāda. | Augsta. Jāuzstāda hipervizors, jāizveido VM, OS, tīkls un porta pārsūtīšana. | Vidēja. Jāuzstāda Docker Desktop, tad `docker compose up`. |
| **Atkarības** | Python 3.7+ (parametram `--directory`). | Hipervizors, Linux ISO vai attēls, virtualizācija BIOS. Hyper-V nav Windows Home versijā. | Docker Desktop, parasti ar WSL2 vai Hyper-V, virtualizācija BIOS, admina tiesības. Lielākām organizācijām jāpārbauda licencēšana. |
| **Izolācija** | Nav. Process darbojas lietotāja kontā un redz visu, ko redz lietotājs. | Vislabākā: atsevišķa OS ar savu failu sistēmu un tīklu. | Laba: procesa līmeņa izolācija, mapi redz tikai tad, ja to pievieno kā volume. |
| **Atkārtojamība** | Vidēja. Atšķirties var Python versija, ceļi un vides mainīgie; palīdz fiksēta versija un starta skripts. | Laba tikai ar eksportētu attēlu vai Vagrant. Citādi manuāla un ar novirzēm. | Augsta. Fiksēts attēla tags (vai digest) un compose fails dod vienādu vidi visos datoros. |
| **Konfigurējams ports** | Jā, arguments vai vides mainīgais skriptā. | Jā, bet divos līmeņos: servera ports un VM porta pārsūtīšana. | Jā, viena rinda compose failā vai `.env`. |
| **HTTP žurnāli** | Raksta stderr ar laiku, metodi, ceļu un kodu. Failā jāpāradresē pašam; nav User-Agent, Referer un formāta konfigurācijas. | Pilna kontrole, ja iekšā ir nginx vai Apache, bet jāuztur pašam. | `docker logs` vai nginx žurnāli volume mapē; formāts konfigurējams. |
| **Galvenie ierobežojumi** | Nav HTTPS, pārvirzīšanas, kešatmiņas galvenēm, žurnālu rotācijas. Nav domāts drošai ekspozīcijai tīklā. | Daudz diska un RAM, lēna palaišana, jāuztur OS atjauninājumi. Pārspīlēts statiskai lapai. | Nepieciešams tīkls attēla pirmajai lejupielādei (vai `docker save/load`), resursu patēriņš, Docker Desktop pārvaldība. |

## Ieteikums: Python `http.server`

Vajadzības ir ļoti vienkāršas: statiska vietne, konfigurējams ports, žurnāli, bez publiska hostinga un datubāzes. Python izpilda visu šo ar vismazāko instalāciju un uzturēšanu 2–3 datoros. Docker dotu labāku atkārtojamību, bet tikai pēc tam, kad katrā datorā būtu uzstādīts Docker Desktop (virtualizācija, admina tiesības, WSL2, iespējamas licences prasības). Tas ir nesamērīgi, lai apkalpotu vienu statisku mapi. VM šajā uzdevumā nedod neko, kas attaisnotu tās izmaksas.

**Kompromisi, ko pieņemat:**
- Izolācijas nav. Servera piesaiste `127.0.0.1` nodrošina, ka lapa nav pieejama citiem tīklā; ja vajag piekļuvi no cita datora, jāmaina uz `0.0.0.0` un jāapzinās ugunsmūra uzvedība.
- Atkārtojamība balstās uz disciplīnu: vienāda Python versija un viens starta skripts repozitorijā.
- Žurnāli ir vienkārši, bez rotācijas.

**Piemērs `start.cmd`** (pāradresācija caur `cmd` dod tīru ASCII failu, atšķirībā no PowerShell 5.1 `>` operatoriem):

```bat
@echo off
if "%PORT%"=="" set PORT=8080
if not exist logs mkdir logs
python -m http.server %PORT% --bind 127.0.0.1 --directory site 2>> logs\access.log
```

Ports maināms ar `set PORT=9000 && start.cmd`. Vietnes faili atrodas mapē `site`.

**Kad pāriet uz Docker:** ja stendam vajadzēs nginx specifisku uzvedību (galvenes, pārvirzīšanas, HTTPS), precīzu atbilstību produkcijas videi vai ja datoru skaits pieaugs un vides novirzes sāks radīt problēmas. Tad der `nginx` attēls ar fiksētu tagu un compose failu, bet vispirms jāpārbauda, vai Docker Desktop konkrētajos datoros vispār ir atļauts un uzstādāms.

## Papildu saruna

Papildu sarunas šajā izrakstā nav pievienotas.

## Cilvēka labojumi

Sākotnējā atbilde nav labota. Ar Codex palīdzību sagatavotā dokumentācijas pārbaude, precizējumi un lēmums: [evidence/verification.md](evidence/verification.md).
