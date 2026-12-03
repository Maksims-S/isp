# Teorētiskā daļa

Tēma Nr. 2: mākslīgā intelekta, piemēram, ChatGPT, pielietojums IT sistēmu pārvaldībā. Zemāk atbildes uz sešiem tēmas pamatjautājumiem. Praktiskos piemērus, uz kuriem atsaucamies, skatīt [eksperimentu plānā](../experiments/README.md).

## 1. Kādas AI sistēmas var izmantot IT pārvaldībā?

AI rīkus IT pārvaldībā var iedalīt trīs grupās.

**Vispārīgi valodas modeļu asistenti** — sarunas rīki, kuriem administrators apraksta uzdevumu un saņem skaidrojumu, komandas vai skriptu:

- **ChatGPT** (OpenAI) — plaši lietots skriptu, konfigurāciju un dokumentācijas sagatavošanai;
- **Gemini** (Google; agrāk saukts **Bard**, pārdēvēts 2024. gadā) — integrēts Google Workspace un Google Cloud vidē;
- **Claude** (Anthropic) — garu dokumentu un žurnālu analīze, koda rakstīšana;
- **Grok** (xAI), **Microsoft Copilot** un atvērtie modeļi (Llama, Mistral, Qwen u.c.), kurus var darbināt arī lokāli, nesūtot datus ārpus organizācijas.

**Programmēšanas un termināļa aģenti** — rīki, kas strādā tieši ar failiem un komandrindu: GitHub Copilot, OpenAI Codex CLI, Claude Code, Cursor. Šajā darbā eksperimenti 01–03 veikti Claude sarunā (Sonnet 5.5), 04–06 ar OpenAI Codex CLI, 07–10 ar Claude Code.

**Pārvaldības sistēmās iebūvēts AI** — uzraudzības, drošības un servisa pārvaldības platformas ar AI funkcijām (sīkāk 6. jautājumā).

## 2. Kā šādas sistēmas ikdienā var izmantot IT administrators?

Atbilstoši uzdevuma virzieniem:

| Virziens | Tipisks AI pielietojums | Mūsu piemērs |
| --- | --- | --- |
| Plānošana | Arhitektūras varianti, risku saraksts, darba soļi | 01 |
| Izvēle | Tehnoloģiju salīdzinājums pēc kritērijiem | 02 |
| Ieviešana | Palaišanas un instalēšanas skripti | 03 |
| Konfigurēšana | Konfigurācijas failu sagatavošana un pārbaude | 04 |
| Kļūdu labošana | Kļūdas paziņojuma skaidrojums, diagnostikas komandas | 05 |
| Uzturēšana | Uzraudzība, žurnālu analīze, rezerves kopijas, tīrīšana | 06–10 |

Papildus: dokumentācijas un instrukciju rakstīšana, nezināmu komandu vai konfigurāciju skaidrošana, incidentu kopsavilkumi, lietotāju pieteikumu klasificēšana, PowerShell/Bash/Ansible skriptu tulkošana starp platformām.

Būtiski — AI neaizvieto administratora pārbaudi. Mūsu darbā katrs AI rezultāts tika palaists izolētā vidē un salīdzināts ar neatkarīgu pārbaudi.

## 3. Kādi ir šādu sistēmu plusi un mīnusi?

**Plusi:**

- **Ātrums.** Darba skripta melnraksts vai diagnostikas plāns minūtēs, nevis stundās.
- **Plašas zināšanas.** AI pārzina daudzas tehnoloģijas un var paskaidrot nepazīstamu kļūdu vai rīku.
- **Strukturēšana.** Labi sakārto plānus, salīdzinājumus un dokumentāciju.
- **Drošības atgādinājumi.** Ja uzvednē prasīts, AI pievieno pārbaudes (piemēram, `-WhatIf`, ceļu validāciju).
- **Pieejamība.** Palīdz arī mazāk pieredzējušam administratoram.

**Mīnusi:**

- **Pārliecinātas kļūdas („halucinācijas").** AI var izdomāt neeksistējošu parametru vai pasniegt minējumu kā faktu. Eksperimentā 07 AI pasniedza kā „visticamāko" cēloni, kuru pārbaude atspēkoja.
- **Vides konteksta trūkums.** AI nezina konkrētās sistēmas detaļas. Eksperimentos 04 un 06 tā piedāvātie ceļi neatbilda stenda struktūrai.
- **Versiju atšķirības.** Komandas var derēt PowerShell 7, bet ne Windows PowerShell 5.1.
- **Nedeterminētība.** Uz to pašu jautājumu var saņemt atšķirīgas atbildes.
- **Atbildība paliek cilvēkam.** Bez pārbaudes AI kods produkcijā ir risks.

## 4. Kādi drošības riski ir saistīti ar AI pielietošanu IT pārvaldībā?

1. **Konfidenciālu datu noplūde.** Paroles, tokeni, iekšējās IP adreses, klientu dati žurnālos vai konfigurācijās, kas iekopēti publiskā AI pakalpojumā, nonāk trešās puses rīcībā. Risinājums: anonimizēt datus, lietot organizācijas līgumā iekļautus vai lokālus modeļus.
2. **Bīstamas komandas.** AI var ieteikt destruktīvu komandu (rekursīva dzēšana, ugunsmūra izslēgšana, `chmod 777`). Risinājums: pārskatīt pirms izpildes, testēt izolētā vidē, lietot `-WhatIf`. Eksperimentā 10 tieši tāpēc skripts ierobežots ar vienu mapi un aizsardzību pret junction.
3. **Nedrošs kods.** Trūkstoša ievades validācija, „zip slip", komandu injekcija. Eksperimentā 09 pārbaudīts arhīvs ar `../` ceļu.
4. **Uzvedņu injekcija (prompt injection).** Ja AI aģents lasa ārējus datus (žurnālus, e-pastus, tīmekļa lapas), tajos ievietots teksts var mēģināt mainīt aģenta uzvedību. Īpaši bīstami aģentiem ar komandrindas piekļuvi.
5. **Pārmērīgas tiesības aģentiem.** AI rīkam ar administratora tiesībām kļūda vai manipulācija var skart visu sistēmu. Risinājums: mazāko tiesību princips, apstiprinājums katrai darbībai.
6. **Piegādes ķēdes riski.** AI var ieteikt neeksistējošu vai ļaunprātīgu pakotni ar līdzīgu nosaukumu.
7. **Pārmērīga uzticēšanās.** Administratora prasmju vājināšanās un pārbaudes izlaišana.

Riskus sistemātiski apraksta OWASP Top 10 for LLM Applications un NIST AI Risk Management Framework.

## 5. Kāda veida IT sistēmu informāciju ir iespējams analizēt ar AI rīkiem?

- **Žurnāli** — tīmekļa servera, sistēmas notikumu (Windows Event Log, syslog), lietotņu žurnāli. Statusu grupēšana, atkārtotu kļūdu meklēšana, anomālijas (eksperiments 07).
- **Konfigurācijas faili** — JSON, YAML, INI, ugunsmūra noteikumi, Dockerfile, Ansible/Terraform; kļūdu un drošības nepilnību meklēšana (eksperiments 04).
- **Kļūdu paziņojumi un komandu izvade** — `netstat`, `ipconfig`, stack trace, izejas kodi (eksperiments 05).
- **Uzraudzības metrikas** — CPU, atmiņa, diska aizpildījums, pieejamības mērījumi; tendences un sliekšņi (eksperiments 06).
- **Skripti un pirmkods** — pārskatīšana, skaidrošana, kļūdu meklēšana.
- **Drošības notikumi** — SIEM brīdinājumi, autentifikācijas mēģinājumi, ievainojamību skenēšanas atskaites.
- **Dokumentācija un pieteikumi** — servisa pieteikumu klasificēšana, zināšanu bāzes meklēšana, incidentu kopsavilkumi.

Ierobežojums: modelim ir ierobežots konteksta apjoms, tāpēc lieli žurnāli vispirms jāfiltrē vai jāapkopo ar parastiem rīkiem. Skaitļus, ko izsaka AI, vajag pārbaudīt neatkarīgi.

## 6. Piemēri, kur IT pārvaldības sistēmā jau ir integrētas AI tehnoloģijas

- **Microsoft Copilot for Security** — incidentu analīze un skriptu skaidrošana Microsoft Defender un Sentinel vidē.
- **Microsoft Intune / Windows Admin Center / Azure** — Copilot palīgs ierīču un mākoņresursu pārvaldībai.
- **ServiceNow Now Assist** — servisa pieteikumu kopsavilkumi, risinājumu ieteikumi, darba plūsmas.
- **Datadog (Bits AI), Dynatrace (Davis AI), Splunk AI Assistant, Elastic AI Assistant** — anomāliju noteikšana, cēloņu analīze, vaicājumu ģenerēšana dabiskā valodā.
- **AWS (Amazon Q, DevOps Guru), Google Cloud (Gemini Cloud Assist)** — mākoņa resursu diagnostika un ieteikumi.
- **GitHub Copilot** — skriptu un infrastruktūras koda (IaC) rakstīšana.
- **Red Hat Ansible Lightspeed** — Ansible playbook ģenerēšana no dabiskās valodas apraksta.
- **Cisco AI Assistant, Juniper Mist AI** — tīkla problēmu diagnostika.

Kopīga iezīme: AI šajās sistēmās strādā ar jau savāktiem datiem (metrikām, žurnāliem, notikumiem) un sniedz ieteikumus, bet izmaiņu apstiprināšana parasti paliek cilvēkam.

## Avoti

- OWASP Top 10 for Large Language Model Applications — https://owasp.org/www-project-top-10-for-large-language-model-applications/
- NIST AI Risk Management Framework — https://www.nist.gov/itl/ai-risk-management-framework
- Microsoft Copilot for Security dokumentācija — https://learn.microsoft.com/copilot/security/
- Ražotāju produktu lapas: ServiceNow, Datadog, Dynatrace, Splunk, Elastic, AWS, Google Cloud, GitHub, Red Hat, Cisco, Juniper.
- Šī darba eksperimenti 01–10: [experiments/README.md](../experiments/README.md).
