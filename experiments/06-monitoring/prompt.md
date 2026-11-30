# Uzvedne — Pieejamības uzraudzība

Šī ir sagatave. Pirms nosūtīšanas aizstāt vietturus ar faktiskajiem datiem; pēc tam saglabāt precīzu nosūtīto tekstu.

## Nosūtāmais teksts

Atbildi latviešu valodā.

Izveido Windows PowerShell 5.1 saderīgu HTTP uzraudzības skriptu mūsu stendam. Tas lasa host un port no konfigurācijas, atkārtoti pārbauda sākumlapu un health.json, pieņem galīgu pārbaudes reižu skaitu, intervālu un taimautu. Sākumlapai jābūt 200 ar tekstu LAN Party; health.json satur service: isp-lab un ir statisks marķieris, nevis veselības API. Pieraksti katras pārbaudes laiku un rezultātu CSV failā zem lab/runtime/. Atgriez kodu 1, ja kaut viena pārbaude neveiksmīga. Pamata check.cmd ir vienreizēja pārbaude; šeit vajadzīga atkārtota uzraudzība. Norādi testu ar ieslēgtu un apturētu serveri.
