# Uzvedne — Veco žurnālu tīrīšana

Šī ir sagatave. Pirms nosūtīšanas aizstāt vietturus ar faktiskajiem datiem; pēc tam saglabāt precīzu nosūtīto tekstu.

## Nosūtāmais teksts

Atbildi latviešu valodā.

Sagatavo Windows PowerShell 5.1 skriptu vecu .jsonl žurnālu tīrīšanai tikai testa mapē lab/runtime/cleanup-demo. Pirms jebkādas dzēšanas pārbaudi absolūto atrisināto ceļu; noraidi reparse points un ceļus ārpus šīs mapes. Nelieto rekursīvu dzēšanu. Atbalsti -WhatIf, izmanto LastWriteTimeUtc un vecuma robežu dienās. Saglabā jaunus failus, failu tieši uz robežas, citu paplašinājumu failus un aktīvo access.jsonl. Pirms tīrīšanas sagatavo izolētu veca, jauna, robežas un aizsargātu failu komplektu. Vispirms parādi -WhatIf, tad faktisko rezultātu ar failu sarakstu pirms un pēc.
