# 09. Atjaunošana no rezerves kopijas

**Statuss:** veikts. AI skripts pieņemts bez labojumiem; 12/12 pārbaudes sekmīgas Windows vidē.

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

- [x] Atjaunots jaunā izolētā mapē, oriģināls nav mainīts.
- [x] Visi paredzētie faili un SHA-256 sakrīt; bojāts fails tiek atpazīts.
- [x] Atjaunotā vietne ir pieejama HTTP un rāda pareizo saturu.

## Pierādījumi

- [prompt.md](prompt.md) un [response.md](response.md) — nosūtītā uzvedne un nelabotā AI atbilde.
- [solution.ps1](solution.ps1) — AI sagatavotais skripts.
- [evidence/windows-checks.txt](evidence/windows-checks.txt) — faktiskā izvade Windows vidē.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | `ca0597a2446a246cbc1a0c786462d6a11a823cff`, Windows PowerShell 5.1.19041.5369, Windows 10.0.19045, Python 3.12.0 |
| AI rīks, modelis, izpildes datums | Claude Code, `claude-opus-5-5`, 03.12.2026 |
| Darbojās ar pirmo atbildi? | Jā. Pirmajā pārbaudē 09 netika izpildīts, jo 08 kļūdas dēļ nebija arhīva; ar labotā 08 arhīvu skripts darbojās bez labojumiem. |
| Atjaunošana | 08 arhīvs atjaunots jaunā mapē `lab/runtime/sites/restore-demo-<id>`; visi 23 manifesta faili un SHA-256 sakrīt. |
| HTTP pārbaude | Atjaunotā vietne palaista uz OS piešķirta porta 55763; `check` → PASS; sākumlapas SHA-256 pa HTTP sakrīt ar oriģinālo `lab/site/index.html`. |
| Bojāta faila tests | Pēc rindas pievienošanas `site/index.html` verifikācija atgrieza kodu 1 un `MISMATCH site/index.html`. |
| Nedrošs arhīvs | Arhīvs ar ierakstu `../../escaped.txt` noraidīts („Unsafe path"), ārpus mapes nekas nav izveidots. |
| Oriģināls | `lab/site` SHA-256 pirms un pēc visām pārbaudēm sakrīt. |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs. |

## Secinājumi

AI izveidoja drošu atjaunošanas procedūru: tikai jauna mape, ceļu validācija pret „zip slip", visu kontrolsummu pārbaude un brīva porta izvēle. Šis eksperiments arī parāda atkarību starp uzdevumiem: kļūda 08 skriptā apturēja arī 09, līdz rezerves kopija tika salabota. Atjaunošana ir pierādīta tikai tad, kad atjaunotā vietne faktiski darbojas un satura kontrolsummas sakrīt.
