# Die Siedler II Gold auf Sailfish OS

[**ARM64-Vorabversion**](https://github.com/maniascending/settlers2-sailfish/releases/tag/v0.1.1-rc.2) · [Stabile Version](https://github.com/maniascending/settlers2-sailfish/releases/latest) · [English guide](README.md) · [Steuerung](#steuerung) · [Stolpersteine](#stolpersteine) · [Selbst bauen](docs/build.md)

![Siedlung mit Bauplätzen, Gebäudenamen und Produktionszahlen. Rechts unter dem hell hinterlegten Hammer sitzt der quadratische Scrollstick.](docs/screenshots/building-sites.png)

*Gold 1.51 mit aktiver Bauhilfe. Aufgenommen auf dem Jolla Phone (2026) mit dem SDL-Software-Renderer.*

Der Port bringt die DOS-Fassung von **Die Siedler II Gold** mit einer angepassten [DOSBox Staging 0.82.2](https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.82.2) aufs Jolla Phone. Du brauchst eine eigene installierte [Gold Edition von GOG](https://www.gog.com/en/game/the_settlers_2_gold_edition). Das Paket enthält weder Spieldaten noch Spielstände.

## Vor dem Start

Diese Anleitung gilt für **v0.1.1-rc.2**. Die Vorabversion härtet den Konfigurationsparser und die Eingabeverarbeitung, behebt ein Datenrennen bei den Maus-Zählern und warnt bei ungültigen Umgebungswerten. Für die stabile Version gibt es eine [eigene Anleitung](https://github.com/maniascending/settlers2-sailfish/blob/v0.1.0/README.de.md).

- **Gerät** — Jolla Phone (2026) mit Sailfish OS 5.2 und ARM64. Die Leisten sind auf Gold 1.51 abgestimmt. Andere Geräte, die History Edition und die Neuauflage zum zehnten Jubiläum sind ungeprüft.
- **Spielerfahrung** — Freies Spiel und mehrere Kampagnenmissionen liefen auf dem Jolla. Mit Touch allein kannst du spielen. Ein Razer Kishi V3 funktioniert ebenfalls.
- **Installation** — Du brauchst weder Root noch Android App Support. Der Starter läuft mit deinen Benutzerrechten außerhalb der Sailjail-Sandbox. Verwende vertrauenswürdige Spieldateien und beachte die [Sicherheitshinweise](SECURITY.md).
- **Ausrichtung** — Stelle Sailfish fest auf **Hochformat**. Das Spiel dreht das Bild selbst. Halte das Telefon quer, mit der Frontkamera links.

## Erstinstallation

### 1. Dateien am Rechner vorbereiten

Lade aus dem [Release](https://github.com/maniascending/settlers2-sailfish/releases/tag/v0.1.1-rc.2) die Dateien `settlers2-sailfish-0.1.1-rc.2-aarch64.tar.gz` und `SHA256SUMS`. Die automatisch erzeugte Quellcode-ZIP enthält kein ausführbares Programm.

Kopiere den **gesamten installierten GOG-Spielordner** neben die beiden Downloads. Nenne die Kopie `S2`. Der GOG-Installer allein reicht nicht. Prüfe vor dem Übertragen diese Namen samt Groß- und Kleinschreibung. Behalte auch alle weiteren Dateien und Unterordner.

```text
S2/
├── S2.EXE
├── DOS4GW.EXE
├── SETTLERS2.ins
├── SETTLERS2.gog
├── DATA/RESOURCE.DAT
├── DRIVERS/MDI.INI
├── DRIVERS/OPL3.MDI
├── GFX/
└── SAVE/MISSION.DAT
```

**Kopiere den kompletten Ordner `SAVE` auch bei einer Neuinstallation.** Das Spiel liest schon vor dem Hauptmenü `SAVE/MISSION.DAT`. Bei einem leeren Ordner bricht es mit `FILE::RESET` ab.

Die kleine Datei `SETTLERS2.ins` verweist auf das große CD-Abbild `SETTLERS2.gog`. Beide gehören direkt neben `S2.EXE`.

### 2. Auf das Jolla übertragen

Aktiviere auf dem entsperrten Telefon [Entwicklermodus und Fernverbindung](https://docs.sailfishos.org/Support/Help_Articles/Enabling_Developer_Mode/). Setze das SSH-Passwort. Schließe das Jolla per USB im Entwicklermodus an oder verwende ein vertrautes WLAN. Jolla beschreibt die Verbindung für [Linux](https://docs.sailfishos.org/Support/Help_Articles/SSH_and_SCP/SSH_and_SCP_Linux/), [macOS](https://docs.sailfishos.org/Support/Help_Articles/SSH_and_SCP/SSH_and_SCP_Mac/) und [Windows](https://docs.sailfishos.org/Support/Help_Articles/SSH_and_SCP/SSH_and_SCP_Windows/).

Öffne **am Rechner** ein Terminal im Ordner mit den Downloads und `S2`. Das Beispiel verwendet eine POSIX-Shell und die USB-Adresse. Passe den Benutzernamen an und nimm im WLAN die Adresse aus den Entwicklerwerkzeugen. Wenn `~/games/settlers2/S2` auf dem Telefon bereits existiert, lies zuerst [Updates und Spielstände](#updates-und-spielstände).

```sh
PHONE=defaultuser@192.168.2.15
ssh "$PHONE" 'mkdir -p ~/games/settlers2'
scp -r S2 "$PHONE:games/settlers2/"
scp settlers2-sailfish-0.1.1-rc.2-aarch64.tar.gz SHA256SUMS "$PHONE:games/settlers2/"
ssh "$PHONE"
```

### 3. Auf dem Telefon installieren

Nach dem letzten Befehl arbeitest du **auf dem Jolla**. Prüfe das Archiv mit deinem normalen Benutzerkonto.

```sh
cd ~/games/settlers2
grep '  settlers2-sailfish-0.1.1-rc.2-aarch64.tar.gz$' SHA256SUMS | sha256sum -c -
```

Erst wenn die Prüfung `OK` meldet, entpackst und installierst du das Paket.

```sh
tar -xzf settlers2-sailfish-0.1.1-rc.2-aarch64.tar.gz
cd settlers2-sailfish-0.1.1-rc.2
sh install.sh --check && sh install.sh
cd ~ && rm -rf ~/games/settlers2/settlers2-sailfish-* ~/games/settlers2/*.tar.gz ~/games/settlers2/SHA256SUMS
```

Öffne **Siedler II** im App-Raster. Der erste Tipp kann den Mauszeiger einfangen. Starte ein freies Spiel und tippe rechts auf den Hammer. Wenn die Menüs zu klein sind, wähle im Hauptmenü des Spiels **640 × 480**. Schalte die Fernverbindung nach der Übertragung wieder aus.

![Der Titelbildschirm von Die Siedler II Gold mit beiden Tastenleisten und dem quadratischen Stick rechts.](docs/screenshots/jolla-title.png)

*Titelbild der Vorabversion mit quadratischem Scrollstick, direkt auf dem Jolla Phone (2026) aufgenommen.*

## Steuerung

| Geste auf der Karte | Wirkung |
| --- | --- |
| Tippen | Linksklick unter dem Finger |
| Sofort wischen | Karte verschieben |
| 450 ms stillhalten, zielen, loslassen | Zeiger mit halber Geschwindigkeit bewegen und klicken |
| Mit zwei Fingern tippen | Rechtsklick |
| Scrollstick rechts auslenken | Karte verschieben. Je weiter du ziehst, desto schneller. Loslassen stoppt die Bewegung. |

**Links von oben nach unten** findest du Status, Gebäudenamen, Zoom, Karte, Nachrichten und Hauptquartier.

**Rechts** folgen Fenster schließen, Pause, Bauhilfe, Stick, Tempo, Speichern und Optionen. Ein kurzer Tipp auf den Hammer schaltet die Bauhilfe um. Hältst du ihn mindestens 350 ms gedrückt, stellt der Port beim Loslassen den vorherigen Zustand wieder her, sofern er die Spielversion erkennt.

**Mit Controller** zeigen die Seiten die Tastenbelegung. Der linke Stick führt den Zeiger, der rechte verschiebt die Karte. A klickt links, B rechts. Halte View für die zweite Ebene. [Alle Kishi-Tasten im Überblick](docs/controller.md)

## Stolpersteine

| Problem | Abhilfe |
| --- | --- |
| Nach einem App-Wechsel liegt der Zeiger zu weit rechts | In v0.1.0 das Spiel schließen, Hochformat fest einstellen und neu starten. Die Vorabversion berücksichtigt die geänderte Fenstergröße automatisch. Lass deine Kalibrierung unverändert. |
| Tipps am oberen Rand landen zu hoch | In der Vorabversion den Wert `DOSBOX_TOUCH_TOP` in `~/games/settlers2/port/dosbox.env` verkleinern und das Spiel neu starten. Voreingestellt sind 30 Pixel. Mit 0 schaltest du die zusätzliche Korrektur aus. |
| Wischen löst einen Klick aus | Innerhalb der ersten 450 ms losziehen. Auf freier Karte beginnen, außerhalb der unteren Symbolleiste. |
| Die Randtasten fehlen oder zeigen Text | Controller abziehen. Unter `~/games/settlers2/port/overlay` müssen zehn BMP-Dateien liegen. |
| Die Tasten leuchten nicht | Der Port liest die Schaltzustände aus dem emulierten Speicher von Gold 1.51. In Menüs und bei unbekannter Version bleiben die Anzeigen neutral. Der Hammer sendet dann einen einzelnen Tastendruck. |
| Dateien oder CD fehlen | Im entpackten Paket `sh install.sh --check` ausführen. Auf doppelte Verzeichnisse wie `S2/S2`, die Schreibweise und die vollständige Übertragung der CD-Dateien achten. |
| Geräusche funktionieren, Musik fehlt | Der Installer stellt die Spielkopie von MT-32 auf OPL3 um und sichert `DRIVERS/MDI.INI.mt32`. Prüfe `OPL3.MDI`. Nach einem Austausch der Spieldaten den Installer erneut ausführen. |
| Ton stockt | Mit `pactl list short sinks` nach `sink.fast` suchen. Fehlt der Ausgang, die Zeile `DOSBOX_PULSE_SINK` entfernen und in `s2.conf` etwa `prebuffer = 120` probieren. Das verzögert den Ton. |
| Das Spiel startet nicht | Im Telefonterminal `~/games/settlers2/port/dosbox-touch --version` aufrufen. Bei fehlenden Bibliotheken die [Systemvoraussetzungen](docs/build.md) prüfen. |

## Kalibrierung und Anpassung

Bearbeite `~/games/settlers2/port/dosbox.env` auf dem Telefon und starte das Spiel neu. Der Installer erhält diese Datei bei Updates. Für einen einmaligen Test haben exportierte Variablen Vorrang, z. B. `DOSBOX_TOUCH_TOP=0 ~/games/settlers2/port/dosbox-touch -conf ~/games/settlers2/port/s2.conf`.

- `DOSBOX_TOUCH_OFFSET` – Finger-Versatz in Bildschirmpixeln quer, horizontal und vertikal. Der gemeldete Berührungspunkt liegt etwa 1 mm unter und leicht links der Zielstelle; der Standard `8,-16` gleicht das aus. Bei konstant versetzten Tipps in eine Richtung hier nachjustieren.
- `DOSBOX_TOUCH_TOP` – zusätzliche Korrektur nach oben für Ein-Finger-Tipps nahe der oberen Spielkante, 0–64 Pixel, Standard 30. Die Fingerspitze verdeckt dort die Kante, deshalb hilft die Korrektur beim Treffen kleiner Schließfelder. Sie kann sich aber auch so anfühlen, als müsste man oben tiefer tippen als das Ziel liegt; dann Wert senken (oder 0 setzen).
- `DOSBOX_MOUSE_TRACE` – auf einen Dateipfad gesetzt, protokolliert jeden Zeigersprung mit Zielkoordinaten und schießt pro Sprung ein Rohbild nach `~/games/settlers2/captures`. Hilfreich bei Meldungen zu Tipp-Versatz: liefert genaue Pixelzahlen.

### Eigenes Icon

Das Starter-Icon ist `~/games/settlers2/port/settlers2-sailfish.png` (172×172). Ersetze es durch ein eigenes PNG gleicher Größe und starte die Oberfläche neu:

```sh
systemctl --user restart lipstick
```

Updates überschreiben das Icon mit dem Release-Artwork; nach einem Update eigene Datei zurückkopieren.

Siehe [docs/layout.md](docs/layout.md) für das Ordner-Muster „ein Ordner pro Spiel“ (`~/games/<spiel>/` mit eigener Kopie der DOSBox-Distribution), damit sich mehrere Spiele nie in die Quere kommen.

## Updates und Spielstände

Beende das Spiel. Sichere **`~/games/settlers2/S2/SAVE/`** auf dem Rechner. Übertrage nur das neue Archiv und die Prüfsummen und wiederhole Schritt 3 mit der neuen Versionsnummer. Der Installer übernimmt `dosbox.env` und alle eigenen Änderungen an `s2.conf`. Eine eigene Tastenreihenfolge stoppt das Update, damit Symbole und Druckflächen zusammenpassen.

Der Installer der Vorabversion erhöht `cpu_cycles_protected` nur dann von 20000 auf 40000, wenn `s2.conf` noch exakt der Vorlage von v0.1.0 entspricht. Hast du die Datei angepasst, kannst du für flüssigeres Scrollen unter `[cpu]` selbst `cpu_cycles_protected = 40000` eintragen.

Die vorige Fassung liegt in `~/games/settlers2/previous.*/port`. Für die Rückkehr bei geschlossenem Spiel den aktuellen Ordner `port` umbenennen und den gewünschten alten Ordner wieder als `~/games/settlers2/port` einsetzen.

Zum Deinstallieren kannst du `~/.local/share/applications/settlers2-sailfish.desktop`, den Programmordner `port`, die alten Fassungen und die Downloads entfernen. **Im Ordner `S2` liegen das Spiel und deine Spielstände.**

## Projekt

[Versionsverlauf](CHANGELOG.md) · [Bauanleitung und Tests](docs/build.md) · [Fehler melden](https://github.com/maniascending/settlers2-sailfish/issues/new/choose) · [Mitmachen](CONTRIBUTING.md)

Danke an die Teams von DOSBox und DOSBox Staging und die Sailfish-Community. Dieses Projekt ist unabhängig. Der Code des Ports steht unter [GPL-2.0-or-later](LICENSE). Die [Quellen und Lizenzhinweise](NOTICE.md) führen die beteiligten Projekte und Screenshots auf.
