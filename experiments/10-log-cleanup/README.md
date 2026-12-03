# 10. Veco žurnālu tīrīšana

**Statuss:** veikts. AI skripts pieņemts bez labojumiem; 13/13 pārbaudes sekmīgas Windows vidē.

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

- [x] -WhatIf neko neizdzēš, bet rāda tikai paredzētos vecos failus.
- [x] Faktiskā palaišana izdzēš tikai vecus atļautos .jsonl failus.
- [x] Robežas, jaunie, cita paplašinājuma un access.jsonl faili saglabājas; ārējs ceļš tiek noraidīts.

## Pierādījumi

- [prompt.md](prompt.md) un [response.md](response.md) — nosūtītā uzvedne un nelabotā AI atbilde.
- [solution.ps1](solution.ps1) — AI sagatavotais skripts.
- [evidence/windows-checks.txt](evidence/windows-checks.txt) — faktiskā izvade Windows vidē.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | `0905ba0ca0d6235cca91e47ea523463b07ae0c2d`, Windows PowerShell 5.1.19041.5369, Windows 10.0.19045, Python 3.12.0 |
| AI rīks, modelis, izpildes datums | Claude Code, `claude-opus-5-5`, 03.12.2026 |
| Darbojās ar pirmo atbildi? | Jā, skripts darbojās bez labojumiem. |
| Testa komplekts | 7 faili ar fiksētu `-NowUtc 2026-12-03T12:00:00Z`, `-Days 7`: divi veci `.jsonl`, robežas fails, jauns fails, `.txt`, `access.jsonl` un vecs fails apakšmapē. |
| `-WhatIf` | Neko neizdzēsa; kā „WOULD DELETE" parādīja tikai `old-30d.jsonl` un `old-8d.jsonl`. |
| Faktiskā palaišana | Izdzēsti tieši `old-30d.jsonl` un `old-8d.jsonl`; saglabāti `boundary.jsonl`, `new-1d.jsonl`, `old-notes.txt`, `access.jsonl`, `nested\old-nested.jsonl`. |
| Negatīvie testi | `lab\runtime` un `cleanup-demo\..\..` noraidīti („path is outside"); junction `cleanup-demo\link` noraidīts („reparse point"); fails aiz junction saglabājās. |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs. |

## Secinājumi

Kad uzvednē drošības prasības bija uzskaitītas skaidri (`-WhatIf`, ceļu validācija, reparse points, bez rekursijas, aizsargātie faili), AI tās visas ieviesa, un skripts darbojās ar pirmo reizi. AI arī pats pamanīja, ka robežas testu bez fiksēta atskaites laika nevar atkārtot, un pievienoja `-NowUtc`. Tomēr drošību pierāda tikai negatīvie testi: ceļš ārpus mapes un junction tika pārbaudīti praktiski, nevis pieņemti no koda lasīšanas.
