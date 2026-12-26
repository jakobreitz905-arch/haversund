# Haversund: Plan und Stand

Stand: 26. Dezember 2026, Version 0.2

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

Du hast mir erlaubt, alle Etappen am Stück zu bauen. Einen Zwischenstand hast du auf dem MacBook geprüft: Er startet und läuft auf „Hoch“ mit durchschnittlich 90 FPS. Dein Wunsch danach: mehr Details und eine lebendigere Stadt. Das ist Etappe 7.

| Etappe | Inhalt | Gebaut | Von dir geprüft |
|---|---|---|---|
| 0 | Grafik-Test, Qualitätsstufen, FPS-Messung | ja | ja, 90 FPS auf „Hoch“ |
| 1 | Figur, Animationen, Kamera, Controller | ja | offen |
| 2 | Stadt, begehbare Räume, Passanten, Minimap, Geheimnisse | ja | offen |
| 3 | Nahkampf, Fernkampf, Deckung, Gegner | ja | offen |
| 4 | acht Aufträge, Dialoge, Speichern | ja | offen |
| 5 | Fahndung, Stadtwache, Autos, Verkehr | ja | offen |
| 6 | Musik, Geräusche, Menüs, Feinschliff | ja | offen |
| 7 | Lebendige Stadt, Straßenszenen, Nebenaufträge, Grafikstufe „Sehr hoch“ | ja | offen |

## Die Stadt

Rund 1 × 1 km: Altstadt mit Marktplatz, Hafen mit Kai und Mole, Frachthafen, Strand mit Seebrücke, Vorort, Wallpark und Tannenwald.

- 13 begehbare Räume: Bootshaus, Hafenkontor, Zeitung, Schiffsbedarf, Kaffeehaus, Fischladen, Kneipe, Museum, Kirche, Stadtwache, Fischhalle, Halle 7, Funkhütte
- Hafenbahn, in der du mitfahren kannst; Autos, die an Kreuzungen warten und hupen
- Passanten je nach Uhrzeit, dazu feste Bewohner mit eigenem Tagesablauf
- Läden mit Öffnungszeiten, ein Bett zum Schlafen, Wetter mit Regen und Sturm
- 12 Flaschenposten, 8 Aussichtspunkte, 10 Tafeln zum Lesen und Botengänge für Taler

## Leben auf der Straße

- 74 Figurenmodelle und 16 Tiermodelle: Leute kaufen ein, sitzen im Straßencafé, führen Hunde aus, fahren Rad, unterhalten sich und spannen bei Regen Schirme auf
- 34 feste Szenen, zum Beispiel Straßenmusik, Schachspieler, Angler, Lagerfeuer am Strand, Hafenarbeiter, Weidetiere und Boote
- Zehn Ereignisse, die zufällig in deiner Nähe passieren: Taschendieb, Autopanne, Tourist, Streit, Mensch über Bord, verlorene Geldbörse, entlaufener Hund, Notarzt, Verfolgungsjagd, Wettlauf
- Ansehen: Wer hilft, wird freundlicher gegrüßt, und der „Haversunder Bote“ berichtet am nächsten Tag
- Fahrräder an zwölf Ständern, frei benutzbar

## Die 14 Nebenaufträge

| Name | Von wem | Worum es geht |
|---|---|---|
| Käpt'n Schnauze | Frau Petersen | einen Mops suchen |
| Rund um den Wall | Wiebke | Radrennen gegen drei andere |
| Taxi Edda | Edda | Fahrgäste ans Ziel bringen |
| Vorsicht, Klavier | Herr Notenboom | ein Klavier heil durch die Stadt fahren |
| Seite drei | Volontär Bosse | Fotos für die Zeitung |
| Die Kairunde | Ringrichter Knut | Boxkampf am Hafen, nur nachts |
| Grünes Leuchten | Dr. Alke Wieck | ein Licht auf dem Wasser aufklären |
| Einundzwanzig | Würfel-Onno | Würfelspiel in der Kneipe |
| Der rechte Stiefel | Angel-Hinni | Angeln auf der Seebrücke |
| Nervensache | Trainer Kalli | Elfmeterschießen am Strand |
| Nur vier Pakete | Postbote Enno | Pakete auf Zeit austragen |
| Fünf fehlen | Schäferin Gesche | Schafe zurücktreiben |
| Unter Wasser | Fischer Focke | eine Liebesgeschichte mit Tauchgang |
| Acht Namen | Swantje | Unterschriften sammeln |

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
3. Mehr Leben in den Hinterhöfen, weitere Räume und Nebenaufträge
