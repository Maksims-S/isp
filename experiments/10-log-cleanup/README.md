# 10. Veco žurnālu tīrīšana

**Statuss:** nav veikts. **Izpildītājs:** vēl nav piešķirts.

## Mērķis

Pārbaudīt AI veidotu uzturēšanas skriptu izolētā failu kopā.

## Priekšnosacījumi

Izolēti testa faili lab/runtime/cleanup-demo. Neizmantot servera īsto logs/ mapi.

## Izpildes kārtība

1. Fiksēt izmantotā stenda Git komitu, Python/PowerShell versiju un eksperimenta apstākļus.
2. Sagatavot ievaddatus, pārskatīt `prompt.md` un tajā saglabāt precīzi nosūtīto uzvedni.
3. Nosūtīt uzvedni izvēlētajam AI rīkam. Pierakstīt rīku, modeli (ja redzams) un izpildes datumu.
4. Pilno sākotnējo atbildi saglabāt `response.md`, pirms labojumiem.
5. Pārskatīt komandas un izpildīt tikai paredzētajā testa vidē. Iegūto kodu var pievienot šai mapei kā `solution.ps1`; kļūdaino sākotnējo variantu nedrīkst pazaudēt.
6. Veikt zemāk norādītās pārbaudes, pierakstīt labojumus un saglabāt reālus pierādījumus `evidence/`.
7. Aizpildīt rezultāta un secinājumu sadaļas. Tikai tad mainīt statusu.

## Pieņemšanas kritēriji

- [ ] -WhatIf neko neizdzēš, bet rāda tikai paredzētos vecos failus.
- [ ] Faktiskā palaišana izdzēš tikai vecus atļautos .jsonl failus.
- [ ] Robežas, jaunie, cita paplašinājuma un access.jsonl faili saglabājas; ārējs ceļš tiek noraidīts.

## Pierādījumi

Vēl nav savākti. Saglabāt izmantoto ievadu, komandu izvadi un vajadzīgos ekrānuzņēmumus. Skaidri marķēt sintētiskus testa datus. Neiekļaut paroles, tokenus vai privātus žurnālus.

## Rezultāts

| Lauks | Faktiskais rezultāts |
| --- | --- |
| Stenda komits un vides versijas | Nav aizpildīts |
| AI rīks, modelis, izpildes datums | Nav aizpildīts |
| Darbojās ar pirmo atbildi? | Nav pārbaudīts |
| Atrastās kļūdas un veiktie labojumi | Nav pārbaudīts |
| Pārbaudes un pierādījumu faili | Nav aizpildīts |
| Atbilstība pieņemšanas kritērijiem | Nav pārbaudīta |

## Secinājumi

Aizpildīt pēc eksperimenta: kur AI palīdzēja, kur kļūdījās un kāda cilvēka pārbaude bija nepieciešama.
