# Haversund: Plan und Stand

Stand: 26. Dezember 2026, Version 0.1

**Kurz gesagt:** ein eigenes 3D-Open-World-Actionspiel in einer nordischen Hafenstadt. Mika Reents kommt nach Hause, weil Onkel Jonte verschwunden ist. Der Leuchtturm ist dunkel, und jemand verdient daran.

## Vorgaben

| Punkt | Vorgabe |
|---|---|
| Gerät | MacBook Air 15" M3, 16 GB, ohne Lüfter |
| Ausgabe | Laptop und Fernseher in 1080p |
| Steuerung | Switch Pro Controller, dazu Tastatur und Maus |
| Technik | Godot 4.8, GDScript, native Mac-App |
| Bildrate | mindestens stabile 30 FPS am Fernseher, 60, wenn möglich |
| Look | Stil A: nordische Hafenstadt, halb realistisch (Bilder in `docs/konzept/`) |
| Inhalte | alles eigen; fremde Bausteine nur mit passender Lizenz (`docs/QUELLEN.md`) |

## Etappen

Du hast mir erlaubt, alle Etappen am Stück zu bauen. Deshalb ist jede gebaut und hier getestet, aber noch keine von dir abgenommen.

| Etappe | Inhalt | Gebaut | Von dir geprüft |
|---|---|---|---|
| 0 | Grafik-Test, Qualitätsstufen, FPS-Messung | ja | offen |
| 1 | Figur, Animationen, Kamera, Controller | ja | offen |
| 2 | Stadt, begehbare Räume, Passanten, Minimap, Geheimnisse | ja | offen |
| 3 | Nahkampf, Fernkampf, Deckung, Gegner | ja | offen |
| 4 | acht Aufträge, Dialoge, Speichern | ja | offen |
| 5 | Fahndung, Stadtwache, Autos, Verkehr | ja | offen |
| 6 | Musik, Geräusche, Menüs, Feinschliff | ja | offen |

## Die Stadt

Rund 1 × 1 km: Altstadt mit Marktplatz, Hafen mit Kai und Mole, Frachthafen, Strand mit Seebrücke, Vorort, Wallpark und Tannenwald.

- 13 begehbare Räume: Bootshaus, Hafenkontor, Zeitung, Schiffsbedarf, Kaffeehaus, Fischladen, Kneipe, Museum, Kirche, Stadtwache, Fischhalle, Halle 7, Funkhütte
- Hafenbahn, in der du mitfahren kannst; Autos, die an Kreuzungen warten und hupen
- Passanten je nach Uhrzeit, dazu feste Bewohner mit eigenem Tagesablauf
- Läden mit Öffnungszeiten, ein Bett zum Schlafen, Wetter mit Regen und Sturm
- 12 Flaschenposten, 8 Aussichtspunkte, 10 Tafeln zum Lesen und Botengänge für Taler

## Die acht Aufträge

| Nr. | Name | Art |
|---|---|---|
| 1 | Heimkehr | Ankommen, erkunden |
| 2 | Der Kompass | Holen, Verfolgen zu Fuß |
| 3 | Der Mann mit der Weste | Beschatten, Fotografieren |
| 4 | Nachtschicht | Schleichen |
| 5 | Kaikampf | Nahkampf |
| 6 | Heiße Fracht | Fahren, Stadtwache abhängen |
| 7 | Leuchtfeuer | Fernkampf mit Deckung |
| 8 | Sturmnacht | alles zusammen, danach der Schluss |

## Meine Annahmen, die du ändern kannst

- Stadtname Haversund, Hauptfigur Mika Reents mit vier Aussehen zur Wahl
- Ton der Geschichte: trockener norddeutscher Humor, kein Blut, Gegner gehen k. o.
- keine Sprachaufnahmen, nur Untertitel
- Geld heißt Taler, Kaffee heilt
- Schwierigkeit Leicht, Normal oder Schwer, jederzeit umstellbar

## Was danach käme

1. Rückmeldung vom Mac: Bildrate, Controller, Lautstärke, Lesbarkeit am Fernseher
2. Tempo, Kamera und Schwierigkeit nach deinem Gefühl nachstellen
3. Mehr Leben in den Hinterhöfen, mehr Nebenaufgaben, weitere Räume
