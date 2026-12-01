# Uzvedne — Aizņemta porta diagnostika

Precīzs teksts, kas 01.12.2026 nosūtīts atsevišķā Codex CLI sesijā.

## Nosūtītais teksts

Atbildi latviešu valodā. Sagatavo risinājumu tikai atbildes tekstā. Neizmanto rīkus un nemaini failus.

Palaižot otru mūsu Python HTTP servera instanci ar to pašu 127.0.0.1:18080, rodas zemāk pievienotā faktiskā kļūda. Izskaidro iespējamo cēloni un sagatavo Windows PowerShell 5.1 diagnostikas soļus, lai atrastu klausītāju, tā PID un procesa informāciju. Norādi arī alternatīvu diagnostikas komandu, ja pamatkomanda nav pieejama. Neapturi nezināmus procesus, nemaini ugunsmūri un neizmanto administratora tiesības bez vajadzības. Balsti diagnozi pievienotajos datos un neizdomā PID.

Izmantotā komanda no repozitorija saknes:
.\start.cmd -ConfigPath .\lab\runtime\05-port-conflict\occupied.json

Faktiskā standarta kļūdas izvade:
Startup failed: [WinError 10048] Only one usage of each socket address (protocol/network address/port) is normally permitted
Procesa izejas kods: 1.

Izmantotā konfigurācija:
{
  "host": "127.0.0.1",
  "port": 18080,
  "site_root": "site"
}

Piedāvā risinājumu ar atsevišķu konfigurāciju .\lab\runtime\05-port-conflict\alternate.json, pārbaudot, vai 18081 ir brīvs. Atstāj pirmo instanci darbojamies un nemaini nevienu esošu konfigurācijas failu. Gan .\start.cmd, gan .\check.cmd ir repozitorija saknē un pieņem -ConfigPath. Relatīvo site_root serveris rēķina no lab/. Norādi precīzas komandas jaunās instances palaišanai un pārbaudei.
