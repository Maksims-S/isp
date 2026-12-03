# 07. HTTP žurnāla analīze

**Statuss:** veikts. Skaitļi un rindu atsauces apstiprinātas neatkarīgi; viena AI hipotēze atspēkota un secinājums labots.

## Mērķis

Novērtēt AI secinājumus pēc skaidri marķēta sintētiska žurnāla un pārbaudīt tos ar neatkarīgu skaitīšanu un faktisku stenda žurnālu.

## Priekšnosacījumi

Sintētiskais ievads [inputs/access.sample.jsonl](inputs/access.sample.jsonl) (8 rindas). Pārbaudei — Python 3.10+. Papildus faktisks žurnāls, ko `lab/server.py` ierakstīja, saņemot pieprasījumus uz porta 18087.

## Kā atkārtot pārbaudi

1. No repozitorija saknes palaid neatkarīgo pārbaudi. Skripts pats saskaita statusus, salīdzina tos ar AI atbildē minētajām rindām un meklē atsauces uz trūkstošo attēlu vietnes failos.

   ```powershell
   python experiments\07-log-analysis\verify.py
   ```

   Sagaidāms `10/10 pārbaudes sekmīgas` un izejas kods `0`.

2. Faktiskam žurnālam palaid stendu, atver sākumlapu un vienu neeksistējošu adresi, piemēram, `http://127.0.0.1:8080/assets/images/missing-cover.jpg`, apturi serveri un palaid:

   ```powershell
   python experiments\07-log-analysis\verify.py --log lab\runtime\logs\access.jsonl
   ```

   Ar faktisku žurnālu sintētiskā ievada skaitļu pārbaudes neizpildās (tie attiecas tikai uz paraugu), bet skripts izdrukā neatkarīgo statusu un 404 ceļu kopsavilkumu.

## Pieņemšanas kritēriji

- [x] Pieprasījumu un statusu skaits pārbaudīts neatkarīgi: 8 pieprasījumi, 4×200 (rindas 1, 2, 5, 8), 4×404 (rindas 3, 4, 6, 7).
- [x] Katram secinājumam norādītas atbilstošās rindas; visas 6 rindu atsauces sakrīt ar `verify.py` rezultātu.
- [x] Hipotēzes nodalītas no faktiem, ievads marķēts kā sintētisks; uzbrukums no 404 netika secināts.

## Pierādījumi

- [prompt.md](prompt.md) un [response.md](response.md) — nosūtītā uzvedne un nelabotā AI atbilde.
- [verify.py](verify.py) — neatkarīga pārbaude, kas neizmanto AI kodu.
- [evidence/verification.txt](evidence/verification.txt) — faktiskā pārbaudes izvade.
- [evidence/live-access.jsonl](evidence/live-access.jsonl) — faktisks stenda žurnāls (tikai `127.0.0.1`, personas datu nav).
- [evidence/windows-checks.txt](evidence/windows-checks.txt) — AI PowerShell komandu izpilde Windows vidē.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | `a2738cc7dd795c867c606d866c63b11cd098abd4`; pārbaude ar Python 3.14 (Linux) |
| AI rīks, modelis, izpildes datums | Claude Code, `claude-opus-5-5`, 03.12.2026 |
| Darbojās ar pirmo atbildi? | Skaitīšana un rindu atsauces — jā, bez kļūdām. Galvenā hipotēze — nē. |
| Atrastās kļūdas un veiktie labojumi | AI hipotēzi H1 („visticamāk, HTML/CSS/JS atsaucas uz `missing-cover.jpg`") pasniedza kā visticamāko. Pārbaude parādīja, ka neviens vietnes fails uz šo attēlu neatsaucas un fails neeksistē. Labotais secinājums: 404 rada ārējs vai manuāls pieprasījums, vietne nav jālabo. AI atbildes 2. solī šāds variants bija paredzēts, tāpēc pārbaudes procedūra pati atklāja kļūdu. Faktiskajā žurnālā tas pats ceļš deva 404 tikai tad, kad pieprasījums bija nosūtīts manuāli. |
| Pārbaudes un pierādījumu faili | `verify.py`, `evidence/verification.txt`, `evidence/live-access.jsonl` |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs. AI piedāvātās PowerShell komandas Windows PowerShell 5.1.19041.5369 vidē deva tos pašus skaitļus (3/3 PASS, [evidence/windows-checks.txt](evidence/windows-checks.txt)). |

## Secinājumi

AI ātri un precīzi saskaitīja ierakstus, sagrupēja kļūdas un korekti atteicās secināt uzbrukumu. Tomēr cēloņa novērtējumā tas izvēlējās „visticamāko" skaidrojumu, ko žurnāls nepamatoja. Šo kļūdu atklāja tikai neatkarīga vietnes failu pārbaude. Žurnālu analīzē AI ir noderīgs kā pirmais filtrs, bet cēloņa secinājumi jāapstiprina ar faktiem no sistēmas.
