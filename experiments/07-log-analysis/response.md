# AI atbilde

- AI rīks: Claude Code (Anthropic).
- Modelis: `claude-opus-5-5`.
- Izpildes datums: 03.12.2026.
- Sesija: atbilde iegūta pirms neatkarīgās pārbaudes; teksts zemāk nav labots.

## Sākotnējā atbilde

**Ievada izcelsme.** Analizēts sintētisks testa žurnāls (8 rindas). Secinājumi attiecas tikai uz šo ievadu un nav pierādījums par reālas vietnes darbību.

### 1. Pieprasījumu skaits pēc statusa

| Statuss | Skaits | Rindas |
| --- | --- | --- |
| 200 | 4 | 1, 2, 5, 8 |
| 404 | 4 | 3, 4, 6, 7 |
| **Kopā** | **8** | 1–8 |

Visi pieprasījumi ir `GET` no viena klienta `127.0.0.1` (lokālais dators). Laika posms: 2026-01-01 12:00:00–12:00:07 UTC, viens pieprasījums sekundē.

### 2. Novērojumi (fakti no žurnāla)

1. **Atkārtots 404 vienam attēlam.** `/assets/images/missing-cover.jpg` pieprasīts 3 reizes, katru reizi 404 — rindas 3, 4, 6. Tas ir 3 no 4 kļūdainajiem pieprasījumiem.
2. **Viens 404 lapai.** `/unknown-page.html` — rinda 7, vienreizējs.
3. **Pamatresursi pieejami.** Sākumlapa `/` (1), `style.css` (2), `app.js` (5) un `health.json` (8) atgriež 200.
4. Visi pieprasījumi nāk no `127.0.0.1`; ārēju klientu žurnālā nav.

### 3. Hipotēzes (nav pierādītas ar šo žurnālu)

- **H1 — salauzta atsauce uz attēlu.** Visticamāk, HTML, CSS vai JavaScript atsaucas uz `missing-cover.jpg`, bet fails vietnē neeksistē (stenda attēlos ir, piemēram, `top-game-02.jpg` … `trending-01.jpg`, bet ne `missing-cover.jpg`). Atkārtojums rindās 3, 4, 6 atbilst lapai, kas pārlādēta vai kurā viena un tā pati atsauce izmantota vairākās vietās. Pārbaude: meklēt nosaukumu vietnes failos.
- **H2 — manuāli ievadīts vai novecojis URL.** `/unknown-page.html` (rinda 7) var būt drukas kļūda, veca grāmatzīme vai tests. Ar vienu ierakstu nevar secināt, ka tas ir sistemātisks.
- **Nav pamata apgalvot uzbrukumu.** 404 paši par sevi nav uzbrukuma pazīme: ir tikai 4 kļūdas, viens lokāls klients, nav raksturīgu skenēšanas ceļu (`/wp-admin`, `/.env`, `../` u.c.), nav lielas intensitātes.

### 4. Ieteiktais labojums

1. Atrast atsauci:
   ```powershell
   Select-String -Path .\lab\site\*.html, .\lab\site\assets\*.js, .\lab\site\assets\*.css -Pattern 'missing-cover' -SimpleMatch
   ```
2. Ja atsauce atrasta — vai nu nomainīt uz esošu attēlu (piem., `top-game-02.jpg`), vai pievienot trūkstošo failu. Ja atsauces nav — 404 radījis ārējs/manuāls pieprasījums, un vietne nav jālabo.
3. `/unknown-page.html` — labot tikai tad, ja kāda lapa uz to atsaucas (tāda pati meklēšana pēc `unknown-page`).

### 5. Atkārtota pārbaude

1. Pēc labojuma palaist stendu (`.\start.cmd`) un vairākas reizes atvērt sākumlapu.
2. Saskaitīt statusus jaunajā žurnālā neatkarīgi no AI:
   ```powershell
   Get-Content .\lab\runtime\logs\access.jsonl | ConvertFrom-Json |
       Group-Object status | Select-Object Name, Count
   Get-Content .\lab\runtime\logs\access.jsonl | ConvertFrom-Json |
       Where-Object status -eq 404 | Group-Object path | Select-Object Name, Count
   ```
3. Pieņemšanas nosacījums: pēc labojuma `missing-cover.jpg` vairs neparādās ar 404.

## Papildu saruna

Nebija.

## Cilvēka labojumi

Skatīt [README.md](README.md#rezultāts) un [evidence/verification.txt](evidence/verification.txt). Skaitļi un rindu atsauces pārbaudīti neatkarīgi ar `verify.py`.
