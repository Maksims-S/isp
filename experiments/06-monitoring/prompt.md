# Uzvedne — Pieejamības uzraudzība

Precīzs teksts, kas 01.12.2026 nosūtīts atsevišķā Codex CLI sesijā.

## Nosūtītais teksts

Atbildi latviešu valodā. Sagatavo risinājumu tikai atbildes tekstā. Neizmanto rīkus un nemaini failus.

Izveido vienu Windows PowerShell 5.1 saderīgu HTTP uzraudzības skriptu mūsu mācību stendam. Skripts atradīsies experiments/06-monitoring/solution.ps1. Noklusējuma konfigurācija ir lab/config/server.json, un to var norādīt ar parametru ConfigPath. Servera JSON lauki ir host, port un site_root. Šajā stendā atļauta tikai adrese 127.0.0.1 un veselu skaitļu porti no 1024 līdz 65535.

Katrā ciklā pārbaudi gan sākumlapu, kam jāatgriež HTTP 200 ar tekstu LAN Party, gan /health.json, kam jāatgriež HTTP 200 ar derīgu JSON un service vērtību isp-lab. Faktiskais saturs ir {"service":"isp-lab","type":"static-content-marker"}. Tas ir statisks marķieris. Esošais check.cmd veic vienreizēju pārbaudi, un šeit vajadzīga atkārtota uzraudzība.

Skriptam jāpieņem galīgs pozitīvs pārbaužu skaits Count, intervāls IntervalSeconds un taimauts TimeoutSeconds katram HTTP pieprasījumam. Pēc pēdējās pārbaudes vairs negaidi intervālu. Katrā ciklā ieraksti UTC laiku, kārtas numuru un PASS vai FAIL konsolē un CSV failā. Izvadi CSV zem lab/runtime/ ar iespēju izvēlēties faila nosaukumu vai ceļu šajā mapē. Izpildi visu norādīto reižu skaitu arī tad, ja viena pārbaude neizdodas. Atgriez kodu 0, ja visas pārbaudes sekmīgas, un 1, ja kaut viena neizdodas.

Norādi precīzas komandas skripta palaišanai no repozitorija saknes un testa secību, lai ar Ctrl+C apturētu testa serveri uzraudzības laikā. Pievieno pārbaudi ar nepareizu health.json marķieri un parādi, kā pārbaudīt CSV un izejas kodu. Komandas start.cmd un check.cmd atrodas repozitorija saknē un pieņem -ConfigPath. Pamata stenda failus nemaini.
