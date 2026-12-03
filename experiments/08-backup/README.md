# 08. Rezerves kopijas izveide

**Statuss:** veikts. Pirmā Windows pārbaude atklāja AI skripta sintakses kļūdu; pēc vienas rindas labojuma visas 11 pārbaudes sekmīgas.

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

- [x] Arhīvā ir site/ un config/ ar visiem sagaidāmajiem failiem.
- [x] Manifestā ir relatīvie ceļi un pārbaudāmi SHA-256.
- [x] Atkārtota palaišana saglabā iepriekšējo arhīvu; runtime un .git nav arhīvā.

## Pierādījumi

- [prompt.md](prompt.md) un [response.md](response.md) — nosūtītā uzvedne un nelabotā AI atbilde.
- [solution.original.ps1](solution.original.ps1) — sākotnējais AI skripts (nedarbojas Windows PowerShell 5.1).
- [solution.ps1](solution.ps1) — labotais skripts (viena rinda).
- [evidence/windows-checks.txt](evidence/windows-checks.txt) — Windows pārbaudes izvade.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | Pirmā pārbaude `0905ba0`, atkārtotā `ca0597a2446a246cbc1a0c786462d6a11a823cff`, Windows PowerShell 5.1.19041.5369, Windows 10.0.19045, Python 3.12.0 |
| AI rīks, modelis, izpildes datums | Claude Code, `claude-opus-5-5`, 03.12.2026 |
| Darbojās ar pirmo atbildi? | Nē. Windows PowerShell 5.1.19041.5369 skriptu nevarēja parsēt: `solution.ps1:49 char:49 Unexpected token ','`. |
| Atrastās kļūdas un veiktie labojumi | Rindā `$files.Add([pscustomobject]@{ path = '{0}/{1}' -f $source.Prefix, $relative ... })` hash literālis atrodas metodes izsaukuma iekavās, tāpēc PowerShell 5.1 komatu `-f` operatora argumentos uztvēra kā metodes argumentu atdalītāju. Labojums: izteiksme ielikta iekavās `('{0}/{1}' -f $source.Prefix, $relative)`. Sākotnējais variants saglabāts `solution.original.ps1`. |
| Pārbaudes un pierādījumu faili | [evidence/windows-checks.txt](evidence/windows-checks.txt) (atkārtotā pārbaude); pirmās pārbaudes kļūdas izvade Git vēsturē, komits `ec554c3` |
| Rezultāts pēc labojuma | 23 faili (1 043 103 baiti) + `manifest.json`. Visi `lab/site` un `lab/config` faili arhīvā, lieku nav, nav `runtime/` vai `.git`, visi ceļi relatīvi ar `/`. SHA-256 no arhīva straumēm sakrīt gan ar oriģināliem, gan ar manifestu. Otrā palaišana izveidoja otru arhīvu, pirmā arhīva SHA-256 nemainījās. |
| Atbilstība pieņemšanas kritērijiem | Izpildīti visi trīs (pēc labojuma). |

## Secinājumi

AI izvēlējās pareizu pieeju: `ZipArchive` ar `/` ceļiem, `FileMode.CreateNew` pret pārrakstīšanu un manifestu ar SHA-256. Tomēr skripts Windows PowerShell 5.1 vidē vispār nepalaidās, jo hash literālis metodes izsaukuma iekavās mainīja komata nozīmi. Šī ir tipiska platformas specifiska kļūda (līdzīgi kā `$args` eksperimentā 03), ko nevar pamanīt, tikai lasot kodu. Pēc vienas rindas labojuma visas integritātes pārbaudes bija sekmīgas.
