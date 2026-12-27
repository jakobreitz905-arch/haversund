# Technik

Für alle, die am Spiel weiterbauen. Zum Spielen brauchst du diese Seite nicht.

## Aufbau

| Ordner | Inhalt |
|---|---|
| `skripte/` | Spiel-Logik in GDScript |
| `shader/` | Oberflächen, Himmel, Wasser, Laub, Regen |
| `szenen/` | Startszene |
| `stadt/` | fertige Stadt: erzeugt, nicht von Hand ändern |
| `figuren/`, `texturen/`, `modelle/`, `ton/`, `schrift/` | Bausteine |
| `daten/` | Quellenangaben für das Spiel |
| `werkzeuge/stadtbau/` | C++-Programm, das die Stadt baut |
| `werkzeuge/pipeline/` | Python-Programme für Texturen, Geräusche, Musik und Figuren |
| `werkzeuge/skripte/` | kurze Befehle zum Bauen, Prüfen und Ausgeben |
| `test/` | Testspieler, Prüfungen, Bilder, Messungen |

Die wichtigsten Skripte:

| Skript | Aufgabe |
|---|---|
| `spiel.gd` | gemeinsamer Stand, Fahndung, Speichern |
| `spieler.gd`, `mensch.gd`, `koerperspiel.gd`, `figur.gd` | Hauptfigur, Bewegungen, Figuren |
| `kamera.gd` | Verfolger-, Auto- und Gesprächskamera |
| `eingabe.gd` | Controller, Tastatur, Knopfnamen |
| `welt.gd` | lädt Stadtteile, Räume und Lampen rund um den Spieler |
| `zeit.gd` | Uhr, Sonne, Wetter |
| `auftraege.gd`, `geschichte.gd` | Bausteine für Aufträge und die acht Aufträge selbst |
| `gegner.gd` | Gegner und Stadtwache zu Fuß |
| `passanten.gd`, `bahn.gd` | Leben in der Stadt |
| `szenen.gd`, `gerede.gd` | feste Straßenszenen und Gespräche der Passanten |
| `ereignisse.gd` | zufällige Ereignisse in der Nähe |
| `neben.gd`, `nebenakte.gd` | Auftraggeber und Ablauf der 14 Nebenaufträge |
| `kapitel.gd`, `zwischenspiel.gd`, `kaltes_wasser.gd`, `freunde.gd` | zweiter Teil, Zwischenspiele, dritter Teil, freiwillige Abende; jede Datei erbt von der davor, die Listen stehen oben |
| `folgen.gd` | gemerkte Entscheidungen, Ruf, Anrufe, Gerede |
| `kleidung.gd` | Farben von Stoff und Haar |
| `radler.gd`, `fahrrad.gd` | Radfahrer im Verkehr und das eigene Fahrrad |
| `tier.gd`, `fauna.gd` | Tiere und Vögel |
| `rucksack.gd`, `ablage.gd` | Vorräte der Spielfigur; Spielstände absturzsicher schreiben und lesen |
| `grenze.gd` | Umkehr am Kartenrand |
| `fahrzeug.gd`, `verkehr.gd`, `streifenwagen.gd` | Fahrphysik, Insassen, Schäden und Feuer; Verkehr; Fahrer-KI der Wache |
| `ton.gd`, `sprache.gd` | Klang, Raumhall, Musik; Untertitel in Sprechsilben zerlegen |
| `gras.gd` | Rasen aus einzelnen Halmen rund um die Kamera, gelesen aus `stadt/rasen.res` |
| `geheimnisse.gd` | Flaschenposten, Läden, Botengänge |
| `hud.gd`, `menue.gd` | Anzeigen und Menüs |
| `einstellungen.gd` | Qualitätsstufen, automatische Auflösung, Startwache |

## Wie die Bildrate gehalten wird

- **Drei Detailstufen** je Bauteil, dazu Fernansichten ganzer Häuserblöcke.
- **Rasen nur in der Nähe:** Halme stehen bis 14 m (Mittel), 22 m (Hoch) oder 40 m (Sehr hoch) um die Kamera, auf „Niedrig“ gar nicht.
- **Automatische Auflösung:** Das 3D-Bild wird je nach Last kleiner oder größer gerechnet, Schrift und Anzeigen bleiben scharf.
- **Vorberechnetes Licht:** Umgebungslicht und Lampen stecken in einem Lichtraum, nur Sonne und wenige Lampen werfen echte Schatten.
- **Schlichte Schattenformen** für Pflanzen: Auf dem Testrechner zeichnet der Wald dadurch mehr als zehnmal schneller.

| Stufe | Auflösung | Schattenkarte | Schattenweite | Sichtweite der Details | Passanten | Autos |
|---|---|---|---|---|---|---|
| Niedrig | 50 bis 67 % von 1080 Zeilen | 2048 | 52 m | 80 % | 24 | 6 |
| Mittel | 58 bis 80 % von 1080 Zeilen | 4096 | 78 m | 100 % | 42 | 10 |
| Hoch | 67 bis 100 % von 1080 Zeilen | 4096 | 100 m | 100 % | 66 | 14 |
| Sehr hoch | 75 bis 100 % von 1440 Zeilen | 8192 | 150 m | 150 % | 92 | 18 |

Die Passanten der festen Szenen kommen dazu. An einem Fernseher mit 1080p rechnet auch „Sehr hoch“ höchstens 1080 Zeilen.

Nur auf „Hoch“ und „Sehr hoch“ sind Spiegelungen auf nassem Boden (SSR) und Kontaktschatten (SSAO) an.

**Startwache:** Kommt ein Start nicht bis ins Hauptmenü oder bleibt das 3D-Bild leer, nimmt das Spiel beim nächsten Start selbst einen verträglicheren Grafikmodus: zuerst den sparsamen Renderer, dann auf dem Mac zusätzlich Vulkan statt Metal.

## Auf dem Mac am Projekt arbeiten

1. Godot 4.8 (Standard, nicht .NET) von [godotengine.org](https://godotengine.org/download/macos/) laden.
2. Godot öffnen, „Importieren“ wählen, `project.godot` in diesem Ordner auswählen.
3. Beim ersten Öffnen liest Godot alle Bausteine ein. Das dauert einige Minuten.
4. Mit dem Abspielknopf oben rechts startet das Spiel.

## Bauen und Prüfen (Linux)

Die Befehle in `werkzeuge/skripte/` sind für einen Linux-Rechner geschrieben, zum Beispiel eine Cloud-Umgebung.

```bash
werkzeuge/skripte/einrichten.sh                    # einmalig: Godot, Übersetzer, Testbildschirm
werkzeuge/skripte/alles.sh                         # Stadt neu bauen und einlesen
godot --headless --path . res://test/skript.tscn -- werkzeuge/navi_bauen.gd   # nach Änderungen an der Stadt: Laufkarte der Gegner
godot --headless --path . res://test/skript.tscn -- werkzeuge/umwege.gd       # danach: Bögen um Hindernisse auf Gehwegen
werkzeuge/skripte/pruef.sh                         # lädt alle Skripte und Shader, meldet Fehler
werkzeuge/skripte/bots.sh "a ab=0 bis=2"           # Testspieler spielt die Aufträge 1 und 2
KAP=h3 WAHL=0,1 MERKE=pakt werkzeuge/skripte/bots.sh "a ab=8 bis=9 zeit=500"   # ein Kapitel wirklich spielen, mit Fahrt und Kampf
werkzeuge/skripte/pruefung.sh "bewegung" "auto"    # einzelne Prüfungen
werkzeuge/skripte/zeichenzeit.sh                   # Zeichenzeit an zehn Orten vergleichen
werkzeuge/skripte/ausgabe.sh Haversund-Mac.zip     # Mac-App erzeugen
godot --headless --path . -s werkzeuge/kleider_messen.gd   # Hautton und Stoffhelligkeit der wählbaren Figuren -> daten/kleider.json
godot --path . res://test/skript.tscn -- werkzeuge/bilder_machen.gd   # Bilder für Inventar und Läden (braucht Grafik)
werkzeuge/skripte/film.sh sprung                   # Bilderfolge einer Bewegung (Liste der Szenen im Skript)
werkzeuge/skripte/portraet.sh a 11 "Female_Adult_04%b04a2a:stehen1:0:.3"   # Nahaufnahme, hier mit gefärbtem Haar
godot --headless --path . -s werkzeuge/figuren_schatten.gd   # Verschattung, Augen- und Haarmasken der Figuren; nach figuren.gd immer laufen lassen
werkzeuge/skripte/packen.sh <eingang.zip> <ziel.zip>   # dichter packen, falls die Zip zum Verschicken zu groß ist
# noch kleiner: Ordner entpacken und mit "tar -cf - Haversund | xz -T0 -6" packen; der Mac entpackt .tar.xz per Doppelklick
werkzeuge/skripte/sicherung.sh Projekt.zip         # Projekt samt Git-Verlauf der Quelltexte einpacken
```

Teile der Prüfung: `gang stolpern ausstieg_wasser bewegung deckung wasser raeume laeden gespraech bahn speichern fahndung auto orte flaschen menue tag klemmt aussteigen parken wegda szenen rad ereignisse ereignisse_ganz geber neben gehwege altstand geloescht nahkampf rucksack rand stimmung schaden autoschuss jagd puppe hechten koennen besitz fuesse abbruch`. `neben` spielt auch die Kapitel des zweiten Teils: `NEBEN=h1,h7` wählt aus, `WAHL=0,2` gibt die Antworten vor (der Reihe nach), `MERKE=pakt,beweis` setzt frühere Entscheidungen, `WERT=hafen:3,wache:-4` den Ruf für `ereignisse_ganz`

`gang` misst jede Grundbewegung: größter Sprung eines Gelenks je Bild und wie weit der Standfuß rutscht. Unter 20 Grad und 60 cm/s wirkt es flüssig (Schlag und Rolle dürfen mehr).

`neben` spielt alle 14 Nebenaufträge durch (`NEBEN="rennen,post"` wählt einzelne aus), `ereignisse_ganz` alle zehn Ereignisse.

Kleine Regelwerke lassen sich ohne die Stadt in Sekunden prüfen:

```bash
godot --headless --path . res://test/skript.tscn -- test/ablage.gd      # ebenso test/rucksack.gd und test/sprache.gd
```

**Spielstände:** `ablage.gd` schreibt erst eine Zwischendatei (`.neu`), behält den letzten guten Stand als Sicherung (`.alt`) und vermerkt eine Version. Ändert sich der Aufbau, `VERSION` hochzählen und in `_heben` einen Schritt ergänzen, sonst passen alte Stände nicht mehr.

**Haltung messen:** Das Skelett liefert beim Auslesen die Pose vor den Korrekturen aus `koerperspiel.gd`. Wer Hände prüft, misst am Knochenhalter (`fig.hand("L").get_parent()`).

**Auftragsautos** tragen das Merkmal `auftrag`: Sie explodieren nicht, und ihre Fahrer steigen nicht von selbst aus.

**Selbstprüfung der Stadt:** Beim Bauen meldet das Programm Löcher im Boden, schwebende Gegenstände und ungültige Ecken. Erst wenn dort „alle Ecken gueltig“ steht, ist die Stadt in Ordnung.

**Grenzen dieser Tests:** Sie laufen ohne Grafikkarte. Sie zeigen, dass alles durchspielbar ist und wie es aussieht, aber nicht, wie schnell es auf dem Mac läuft.

## Dateien auf dem Mac

`~/Library/Application Support/Godot/app_userdata/Haversund/`

| Datei | Inhalt |
|---|---|
| `spielstand.json` | Spielstand, daneben `.alt` als Sicherung |
| `einstellungen.cfg` | Einstellungen |
| `leistungstest.txt` | Ergebnis des letzten Leistungstests |
| `startwache.cfg` | merkt sich fehlgeschlagene Starts |
| `logs/` | Protokolle, hilfreich bei Fehlern |

Wer die Einstellungen löscht, startet mit den Standardwerten.
