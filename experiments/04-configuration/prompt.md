# Uzvedne — Konfigurācijas maiņa

Šī ir sagatave. Pirms nosūtīšanas aizstāt vietturus ar faktiskajiem datiem; pēc tam saglabāt precīzu nosūtīto tekstu.

## Nosūtāmais teksts

Atbildi latviešu valodā.

Mūsu lab/server.py lasa JSON ar host, port un site_root. Pašreizējās vērtības: 127.0.0.1, 8080, site. Relatīvais site_root tiek rēķināts no lab/. Atļauta tikai vietne zem lab/site vai lab/runtime/sites, un host jāpaliek 127.0.0.1. Sagatavo PowerShell komandas, kas izveido vietnes kopiju lab/runtime/sites/config-demo, izmaina kopijas sākumlapā skaidri redzamu marķieri un izveido alternatīvu JSON ar portu 8081. Saglabā konfigurāciju lab/runtime/config-demo.json. Nemaini oriģinālo vietni vai pamata konfigurāciju. Norādi palaišanu ar start.cmd -ConfigPath un pārbaudi jauno adresi, saturu un kļūdainu portu.
