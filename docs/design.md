# Vietnes dizains

## Virziens

LAN Party ir neliela spēļu kluba atklājumu vietne: izvēlies vakara noskaņu, atrodi spēli un saglabā savu izlasi. Viena sākumlapa ar katalogu, izlasi un kluba aprakstu. Spēles apraksts atveras vietējā dialogā; pirkumi un reģistrācija nav vajadzīgi.

## Lugx Gaming vizuālā sistēma

Par pamatu izmantots lietotāja izvēlētais TemplateMo 589 Lugx Gaming. Izmantoti komplekta attēli, Poppins fonts un tā galvenās proporcijas; nav pārņemts jQuery, Bootstrap, karuseļu vai priekšielādes ekrāna kods.

| Elements | Izvēle |
| --- | --- |
| Fonts | Lokāls Poppins, svari 400, 500, 600, 700 |
| Pamatkrāsa | `#0071f8` |
| Akcents | `#ee626b` |
| Teksts | `#1e1e1e`; sekundārais `#595959` |
| Virsmas | Balta, `#eeeeee`, `#f7f7f7` |
| Saturs | Maksimāli 1296 px; lielā ekrānā 24 px ārējās malas |
| Kartītes | 25 px stūri, 24–25 px iekšējās atkāpes, 24–30 px atstarpes |
| Pogas | Vismaz 50 px augstums, 25 px stūri, 30 px horizontālās atkāpes |
| Sekcijas | 120 px atstarpe; mazākos ekrānos 80 px |
| Ievada daļa | Zils oriģinālā fona attēls, liels virsraksts, attēls pa labi, 150 px apakšējie stūri |

Atšķirībā no oriģināla uz koraļļkrāsas pogām ir tumšs teksts salasāmībai. Mazie koraļļkrāsas teksti ir tumšāki (`#ad2935`). Dizaina struktūra un krāsu lomas saglabātas.

## Modern Web Guidance

Pirms realizācijas ar projekta CLI meklēti adaptīvu kartīšu un pieejamu dialogu piemēri; izlasītas `responsive-design`, `card`, `dialog`, `accessibility`, `html` un `forms` vadlīnijas.

- Semantiski `header`, `nav`, `main`, `section`, `article`, `search` un native pogas.
- Redzama meklēšanas etiķete, pārejas saite uz saturu, skaidras fokusa apmales.
- Dabisks `<dialog>` ar `showModal()`, redzamu aizvēršanas pogu un pārlūka `Esc`/fokusa vadību.
- Kartīšu attēlu izmēri un proporcijas rezervē vietu; galvenais attēls ir prioritārs, zemākie ielādējas atlikti.
- CSS Grid, kartīšu konteinera vaicājums un fontu `clamp()`; mobilais izkārtojums bez horizontāla slīdņa.
- Saglabāšanas stāvoklim ir arī “✓”, ne tikai krāsa; pieejams `aria-pressed`.
- Atbalstīts samazinātas kustības un piespiedu krāsu režīms.
- `localStorage` kļūmes gadījumā izlase turpina darboties atmiņā un parāda skaidrojumu.

## Pārbaude pārlūkā

Pārbaudīt 1440, 768 un 390 px platumā; arī 200% tālummaiņu. Ar Tab/Shift+Tab sasniegt vadīklas, ar Enter/Space tās aktivizēt, ar Esc aizvērt dialogu. Pārbaudīt tukšu meklējumu, neatrastu spēli, filtru, saglabāšanu, pārlādi un noņemšanu no izlases. Šis saraksts ir manuālās pārbaudes plāns, nevis apgalvojums, ka visas pārlūka pārbaudes jau veiktas.
