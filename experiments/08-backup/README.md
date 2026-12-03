# 08. Rezerves kopijas izveide

**Statuss:** AI atbilde iegūta, skripts sagatavots; **gaida faktisko pārbaudi Windows vidē.**

## Mērķis

Ar AI sagatavot pārbaudāmu vietnes un konfigurācijas rezerves kopiju ar SHA-256 manifestu.

## Priekšnosacījumi

Windows PowerShell 5.1 un Python 3.10+. Visi testa faili tiek veidoti zem `lab/runtime/` (Git to ignorē).

## Kā izpildīt pārbaudi

No repozitorija saknes Windows datorā:

```powershell
.\experiments\run-windows-checks.cmd
```

Kopīgais pārbaudes skripts izveido arhīvu, neatkarīgi salīdzina katru ierakstu ar `lab/site` un `lab/config` failiem, pārrēķina SHA-256 no arhīva straumēm, salīdzina ar manifestu un palaiž skriptu otrreiz. Izvade tiek saglabāta `evidence/windows-checks.txt`. Komandas atsevišķai manuālai atkārtošanai ir [response.md](response.md).

## Pieņemšanas kritēriji

- [ ] Arhīvā ir site/ un config/ ar visiem sagaidāmajiem failiem.
- [ ] Manifestā ir relatīvie ceļi un pārbaudāmi SHA-256.
- [ ] Atkārtota palaišana saglabā iepriekšējo arhīvu; runtime un .git nav arhīvā.

## Pierādījumi

- [prompt.md](prompt.md) un [response.md](response.md) — nosūtītā uzvedne un nelabotā AI atbilde.
- [solution.ps1](solution.ps1) — AI sagatavotais skripts.
- `evidence/windows-checks.txt` — tiks izveidots Windows pārbaudē.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | Tiks aizpildīts pēc Windows pārbaudes |
| AI rīks, modelis, izpildes datums | Claude Code, `claude-opus-5-5`, 03.12.2026 |
| Darbojās ar pirmo atbildi? | Nav pārbaudīts |
| Atrastās kļūdas un veiktie labojumi | Nav pārbaudīts |
| Pārbaudes un pierādījumu faili | `evidence/windows-checks.txt` (pēc pārbaudes) |
| Atbilstība pieņemšanas kritērijiem | Nav pārbaudīta |

## Secinājumi

Aizpildīt pēc Windows pārbaudes.
