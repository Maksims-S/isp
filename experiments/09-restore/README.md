# 09. Atjaunošana no rezerves kopijas

**Statuss:** AI atbilde iegūta, skripts sagatavots; **gaida faktisko pārbaudi Windows vidē.**

## Mērķis

Pierādīt, ka no 08 rezerves kopijas var atjaunot pareizu saturu izolētā mapē.

## Priekšnosacījumi

Windows PowerShell 5.1 un Python 3.10+. Visi testa faili tiek veidoti zem `lab/runtime/` (Git to ignorē).

## Kā izpildīt pārbaudi

No repozitorija saknes Windows datorā:

```powershell
.\experiments\run-windows-checks.cmd
```

Kopīgais pārbaudes skripts atjauno 08 arhīvu, salīdzina failus ar oriģinālu, palaiž atjaunoto vietni uz brīva porta, salīdzina HTTP sākumlapu baitu līmenī, sabojā vienu failu un pārbauda, ka tas tiek atpazīts, kā arī pārbauda arhīvu ar `../` ceļu. Izvade tiek saglabāta `evidence/windows-checks.txt`. Komandas atsevišķai manuālai atkārtošanai ir [response.md](response.md).

## Pieņemšanas kritēriji

- [ ] Atjaunots jaunā izolētā mapē, oriģināls nav mainīts.
- [ ] Visi paredzētie faili un SHA-256 sakrīt; bojāts fails tiek atpazīts.
- [ ] Atjaunotā vietne ir pieejama HTTP un rāda pareizo saturu.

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
