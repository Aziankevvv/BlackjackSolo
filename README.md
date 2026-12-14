# CC Blackjack Multiplayer
<p align="center">
  <a href="https://github.com/MavricMC/CC-BlackjackMP/releases/"><img src="https://img.shields.io/github/downloads/MavricMC/CC-BlackjackMP/total.svg" alt="GitHub All Releases"/></a>
  <a href="https://github.com/MavricMC/CC-BlackjackMP/releases/"><img src="https://img.shields.io/github/release/MavricMC/CC-BlackjackMP.svg" alt="Release"/></a>
</p>

A casino style blackjack multiplayer game for computer craft fork CC:Tweaked a minecraft mod.

Die angepasste `game.lua` erlaubt ein bis drei Personen pro Runde; jede Bankkarte kann nur an einem Platz verwendet werden. Sobald der erste Einsatz bestätigt ist, erscheint ein Countdown von zehn Sekunden. Danach startet die Runde mit allen Spielern, die ihren Einsatz bestätigt haben.

# How to install.

To install this github repository in CC-Tweaked you must first run `pastebin run dgrAh4CY` to install gitGet then run `gitGet install MavricMC/CC-BlackjackMP`.


To install the mirror client on the player computers do `pastebin run vzuUKwJW`

Go Watch this [video](https://youtu.be/qBVsHSguh2Y) for how to setup the multiplayer blackjack.

Go Watch this [video](https://youtu.be/jQCn8s4qmc8) for how to setup the banking server.

## Solo-Modus

`solo.lua` startet eine Einzelspieler-Version direkt auf dem Blackjack-Computer. Sie braucht keine Mirror-Computer. Verbinde die Computer per Rednet-Modem miteinander und mit dem vorhandenen Bankserver (ID `6829`). Jeder braucht ein Diskettenlaufwerk und einen Touchmonitor an der Oberseite (`top`). Kopiere `solo.lua` und `solo-limits.lua` auf beide Computer ins Hauptverzeichnis. Die Bankverbindung verwendet ATM `casino_1` und das Modem an der linken Seite; diese Einstellungen stehen oben in `solo.lua`.

Starte genau einen der beiden Computer mit `solo host` und anschließend den anderen mit `solo client`. Der Host verwaltet den gemeinsamen Zähler und muss erreichbar bleiben. Ohne Verbindung zum Host warten beide Automaten, bevor sie neue Einsätze annehmen. Auf dem Host speichert `/blackjack_solo_limits.dat` die gemeinsamen Daten. Beim ersten Start als Client werden vorhandene lokale Zähler des zweiten Computers einmalig zu den Host-Zählern addiert; bereits abgelaufene Cooldowns werden dabei zurückgesetzt. Den gewählten Host danach beibehalten.

Für automatischen Start kopiere auf dem Host `solo-startup-host.lua` nach `/startup.lua` und auf dem Client `solo-startup.lua` nach `/startup.lua`.

Der maximale Gesamteinsatz pro Hand beträgt 5.000 $, auch beim Verdoppeln. Nach 20 angenommenen Einsätzen ist die Floppy-ID auf beiden Automaten 20 Minuten gesperrt; beim erneuten Einlegen zeigt der Monitor die verbleibende Zeit. Die Daten bleiben auf dem Host nach einem Neustart erhalten.

PIN und Einsatz gibst du über das Touch-Ziffernfeld ein. Mit **EXIT** in der Einsatzansicht verlässt du die Sitzung. Am Tisch tippst du auf **HIT**, **STAND** oder **DOUBLE**. Bei einem Gewinn wird das Doppelte des Einsatzes ausgezahlt, Push gibt den Einsatz zurück. Ohne Monitor bleibt Tastatureingabe verfügbar; zum Verlassen `exit` eingeben.

Bei der Einsatzeingabe zeigt **Card ID** die erkannte Floppy, **Total played** die gespeicherte Gesamtzahl der Runden und beispielsweise **20/19 left**, dass noch 19 von 20 Runden vor der nächsten Pause möglich sind. Die ID und Zähler bleiben auch nach dem Auswerfen der Floppy auf dem Host gespeichert. Vor Einführung des Gesamtzählers bereits zurückgesetzte Zähler können nicht wiederhergestellt werden.

Zum Beenden des Programms halte am Startbildschirm Ctrl+T gedrückt und gib das Administratorpasswort `Filipp` auf der Computertastatur ein. Während einer laufenden Sitzung ist Ctrl+T gesperrt. Ctrl+R startet den Computer weiterhin neu; das Spiel startet dann erneut. CC:Tweaked lässt den Neustart nicht aus einem Lua-Programm heraus sperren.
