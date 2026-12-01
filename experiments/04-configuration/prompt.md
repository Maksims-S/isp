# Uzvedne — Konfigurācijas maiņa

Precīzs teksts, kas 01.12.2026 nosūtīts atsevišķā Codex CLI sesijā.

## Nosūtītais teksts

Atbildi latviešu valodā. Sagatavo risinājumu tikai atbildes tekstā. Neizmanto rīkus un nemaini failus.

Mūsu Windows PowerShell 5.1 mācību stendā `lab/server.py` lasa JSON ar laukiem `host`, `port` un `site_root`. Pamata vērtības ir `127.0.0.1`, `8080` un `site`. Relatīvo `site_root` serveris rēķina no `lab/`. Atļautas tikai vietnes zem `lab/site` un `lab/runtime/sites`, adrese `127.0.0.1` un veselu skaitļu porti no 1024 līdz 65535.

Sagatavo vienu PowerShell komandu bloku izpildei no repozitorija saknes. Tam jākopē `lab/site` uz `lab/runtime/sites/config-demo`, jāpievieno skaidri redzams marķieris `ISP CONFIG DEMO 04` tikai kopijas sākumlapai un jāizveido `lab/runtime/config-demo.json` ar portu 8081. Sagatavo arī atsevišķu konfigurāciju `lab/runtime/config-demo-invalid.json` ar portu 80 negatīvajai pārbaudei. Saglabā vietnes teksta UTF-8 kodējumu un neizmaini pamata konfigurāciju vai oriģinālo vietni. Ja testa mērķi jau eksistē, nepārraksti tos.

Kopijas sākumlapā ir `<h1 id="saturs" tabindex="-1">Tavs vakars.<br>Tavi spēles noteikumi.</h1>` un teksts `LAN Party`. `health.json` saturs ir `{"service":"isp-lab","type":"static-content-marker"}`. Nemaini `service` vērtību, jo to pārbauda esošais `check.cmd`.

Pēc sagatavošanas bloka norādi precīzas komandas servera palaišanai ar `start.cmd -ConfigPath`, pārbaudei ar `check.cmd`, HTTP statusa un kopijas marķiera pārbaudei, oriģināla nemainīguma pārbaudei un starta kļūdas koda pārbaudei nederīgam portam.
