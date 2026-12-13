# CC Blackjack Multiplayer
<p align="center">
  <a href="https://github.com/MavricMC/CC-BlackjackMP/releases/"><img src="https://img.shields.io/github/downloads/MavricMC/CC-BlackjackMP/total.svg" alt="GitHub All Releases"/></a>
  <a href="https://github.com/MavricMC/CC-BlackjackMP/releases/"><img src="https://img.shields.io/github/release/MavricMC/CC-BlackjackMP.svg" alt="Release"/></a>
</p>

A casino style blackjack multiplayer game for computer craft fork CC:Tweaked a minecraft mod.

# How to install.

To install this github repository in CC-Tweaked you must first run `pastebin run dgrAh4CY` to install gitGet then run `gitGet install MavricMC/CC-BlackjackMP`.


To install the mirror client on the player computers do `pastebin run vzuUKwJW`

Go Watch this [video](https://youtu.be/qBVsHSguh2Y) for how to setup the multiplayer blackjack.

Go Watch this [video](https://youtu.be/jQCn8s4qmc8) for how to setup the banking server.

## Solo-Modus

`solo.lua` startet eine Einzelspieler-Version direkt auf dem Blackjack-Computer. Sie braucht keine Mirror-Computer. Verbinde den Computer mit dem vorhandenen Bankserver (ID `6829`) und einem Diskettenlaufwerk. Lege `solo.lua` auf den Computer und starte es mit `solo`. Die Bankverbindung verwendet ATM `casino_1` und das Modem an der linken Seite; diese Einstellungen stehen oben in `solo.lua`.

Am Tisch gibst du `h` für eine Karte, `s` zum Halten oder `d` zum Verdoppeln ein. Gewinne zahlen den Einsatz plus 95 % des Einsatzes aus, Push gibt den Einsatz zurück.
