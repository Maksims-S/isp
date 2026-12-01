# 04. Konfigurācijas maiņa

**Statuss:** veikts. Risinājums pieņemts pēc palaišanas un pārbaudes komandu ceļu labošanas.

**Izpilde:** uzdevums veikts ar Codex pēc lietotāja pieprasījuma. Grupas dalībnieka vārds jānorāda kopējā ieguldījumu uzskaitē.

## Mērķis

Izmantot AI, lai sagatavotu LAN Party kopiju ar redzamu marķieri un palaistu to uz porta 8081, saglabājot pamata stendu uz porta 8080. Pārbaudīt, kā serveris apstrādā konfigurāciju ar nederīgu portu.

## Priekšnosacījumi

Windows PowerShell 5.1, Python 3.10+ un brīvs ports 8081. Kopiju un abus konfigurācijas failus izveido zem `lab/runtime/`.

## Kā atkārtot pārbaudi

1. Repozitorija saknē sagatavo kopiju un konfigurācijas. Ja tās jau sagatavotas, pārej uz 2. soli. Skripts atsakās pārrakstīt esošus testa failus.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\experiments\04-configuration\solution.ps1
   ```

2. No repozitorija saknes palaid kopiju.

   ```powershell
   .\start.cmd -ConfigPath .\lab\runtime\config-demo.json
   ```

3. Otrā PowerShell logā no repozitorija saknes pārbaudi kopiju. Pārlūkā atver `http://127.0.0.1:8081/` un zem galvenā virsraksta atrodi `ISP CONFIG DEMO 04`.

   ```powershell
   .\check.cmd -ConfigPath .\lab\runtime\config-demo.json
   $page = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8081/'
   $page.StatusCode
   $page.Content.Contains('ISP CONFIG DEMO 04')
   git diff --exit-code HEAD -- lab/config/server.json lab/site
   ```

   Sagaidāms `PASS`, HTTP `200`, `True` un tukšs Git diff tīrā repozitorija kopijā. Pēc pārbaudes serveri apturi ar Ctrl+C.

4. Pārbaudi sintētisko nederīgās konfigurācijas piemēru. Sagaidāma porta validācijas kļūda un izejas kods `1`.

   ```powershell
   .\start.cmd -ConfigPath .\lab\runtime\config-demo-invalid.json
   $LASTEXITCODE
   ```

## Pieņemšanas kritēriji

- [x] Adrese `http://127.0.0.1:8081/` atgrieza HTTP 200 un kopijas marķieri `ISP CONFIG DEMO 04`. Arī `health.json` atgrieza HTTP 200, un `check.cmd` izdeva `PASS`.
- [x] Pamata konfigurācijai un oriģinālajai vietnei sakrita visu 23 failu SHA-256 kontrolsummas un failu saraksts. Git diff bija tukšs, un pamata vietne uz porta 8080 atgrieza HTTP 200 bez kopijas marķiera.
- [x] Sintētiskā konfigurācija ar portu 80 izraisīja validācijas kļūdu un izejas kodu `1`.

## Pierādījumi

- [prompt.md](prompt.md) — teksts, kas nosūtīts atsevišķā Codex CLI sesijā.
- [response.md](response.md) — pilna sākotnējā atbilde un pārbaudē konstatētie labojumi.
- [solution.ps1](solution.ps1) — sagatavošanas bloks no sākotnējās AI atbildes.
- [evidence/verification.txt](evidence/verification.txt) — faktiskā komandu izvade, tostarp sākotnējo ceļu kļūdas, HTTP rezultāti, nederīgās konfigurācijas atteikums un kontrolsummu pārbaude.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | `a9c18e185e04e76a1c73794718d666f52581b45b`, Windows PowerShell 5.1.19041.6456, Python 3.14.10 |
| AI rīks, modelis, izpildes datums | OpenAI Codex CLI, `gpt-6.2-sol`, 01.12.2026 |
| Pirmās atbildes rezultāts | Sagatavošanas bloks izpildījās ar kodu 0. Trīs palaišanas un pārbaudes komandas ar `.\lab\` prefiksu izraisīja `CommandNotFoundException`. |
| Labojums un pārbaudes papildinājums | Abus `.cmd` failus izsauca no repozitorija saknes. SHA-256 salīdzinājumu paplašināja uz pamata konfigurāciju un visiem vietnes failiem. |
| Atkārtota sagatavošana | Esošais mērķis tika noraidīts ar kodu 1. Visi 24 testa faili saglabājās ar tām pašām kontrolsummām. |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs. |

## Secinājumi

AI sagatavoja lietojamu PowerShell bloku, kas izolēja konfigurācijas izmēģinājumu un saglabāja vietnes kodējumu. Pirms ieviešanas komandu ceļi bija jāsalīdzina ar repozitorija struktūru. HTTP pārbaude apstiprināja, ka jaunais ports sniedz tieši kopijas saturu, un kontrolsummu salīdzinājums apstiprināja, ka oriģinālie faili palikuši nemainīgi.
