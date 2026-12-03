# 10. Veco žurnālu tīrīšana

**Statuss:** AI atbilde iegūta, skripts sagatavots; **gaida faktisko pārbaudi Windows vidē.**

## Mērķis

Pārbaudīt AI veidotu uzturēšanas skriptu izolētā failu kopā.

## Priekšnosacījumi

Windows PowerShell 5.1 un Python 3.10+. Visi testa faili tiek veidoti zem `lab/runtime/` (Git to ignorē).

## Kā izpildīt pārbaudi

No repozitorija saknes Windows datorā:

```powershell
.\experiments\run-windows-checks.cmd
```

Kopīgais pārbaudes skripts izveido testa komplektu ar fiksētu laiku, palaiž ar `-WhatIf` un bez tā, salīdzina failu sarakstus pirms un pēc, pārbauda ceļus ārpus mapes un junction. Izvade tiek saglabāta `evidence/windows-checks.txt`. Komandas atsevišķai manuālai atkārtošanai ir [response.md](response.md).

## Pieņemšanas kritēriji

- [ ] -WhatIf neko neizdzēš, bet rāda tikai paredzētos vecos failus.
- [ ] Faktiskā palaišana izdzēš tikai vecus atļautos .jsonl failus.
- [ ] Robežas, jaunie, cita paplašinājuma un access.jsonl faili saglabājas; ārējs ceļš tiek noraidīts.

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
