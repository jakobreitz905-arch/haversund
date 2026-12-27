# Haversund: Plan und Stand

Stand: 27. Dezember 2026, Version 0.6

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
| 8 | Rucksack, Kartenrand, Stimmung, Sprechstimmen, Autos mit Schäden und Verfolgungsjagden | ja | offen |
| 9 | Echter Autoinnenraum, Fallphysik im Kampf, zweiter Teil der Geschichte mit Entscheidungen und drei Enden, Ruf, Läden | ja | offen |
| 10 | Ruf, Läden, Fähigkeiten, Ausrüstung, eigene Autos, Aussehen | ja | offen |
| 11 | Neue Bewegungen und Personen, Tauchen, dritter Teil der Geschichte, Abende mit Freunden | ja | offen |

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

## Neu in Etappe 8

- **Rucksack** (Taste I oder im Pausenmenü): Waffen wechseln, Kaffee, Fischbrötchen und Verbandszeug benutzen; Einkaufen im Fischladen und bei Herrn Quast
- **Nahkampf:** früh gedrückte Schläge zählen, Treffer halten das Bild kurz an, Schaulustige bleiben stehen und filmen
- **Autos:** Fahrer mit Händen am Lenkrad, Beifahrer, Beulen, Kratzer, gesprungene Scheiben, platte Reifen, Feuer und Explosion
- **Verfolgungen:** aus dem Auto schießen (rechte Maustaste oder L halten); ab Stufe 3 rammt und schießt die Wache, ab Stufe 4 kommen Straßensperren. Während der Aufträge und auf „Leicht“ eine Stufe später
- **Stimmung:** Tiefenunschärfe in Gesprächen, sattere Abende, Seenebel am Morgen, Hall je nach Ort, Kamera mit Körpergefühl
- **Sprechstimmen:** Silben ohne echte Worte, passend zum Untertitel, jede Figur mit eigener Tonlage
- **Kartenrand:** Wald statt kahler Hügel; wer zu weit geht oder schwimmt, kommt mit einem Spruch zurück
- **Spielstand:** Sicherung schützt vor Datenverlust bei einem Absturz
- **Kampf:** Fäuste und Tritte treffen den Körper wirklich, Getroffene zucken zurück und fallen mit echter Physik, Gegner weichen aus
- **Autos innen:** offener Fahrgastraum mit Sitzen, Armaturen und Dachhimmel, neue Räder
- **Bild:** Türen ohne Kamerasprung und Flackern, Shader werden beim Laden vorgewärmt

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

## Zweiter Teil: Stille Teilhaber

Nach der Sturmnacht gibt es keine feste Reihenfolge mehr. Mehrere Kapitel sind gleichzeitig offen, und was du entscheidest, ändert die nächsten. Auch ein Fehlschlag geht weiter, statt neu zu laden.

| Kapitel | Öffnet sich nach | Was davon abhängt |
|---|---|---|
| Die Schwester | Teil 1 | Absage, Pakt oder doppeltes Spiel mit Vesna Rolvering |
| Schwarze Ladung | Pakt | abliefern, etwas behalten oder die Wache rufen |
| Kein Fußbreit | Absage | was mit dem gefangenen Schläger geschieht |
| Der Zeuge | Die Schwester | sagt Janssen aus, verschwindet er, oder erwischt es ihn |
| Das Kassenbuch | Der Zeuge | druckt der Bote auch Jontes Namen |
| Zwei Löffel Zucker | Das Kassenbuch | wie es mit Onkel Jonte weitergeht |
| Rauch über der Ankergasse | Das Kassenbuch | rettest du alle, bleibt das Café offen |
| Stille Teilhaber | beide davor | drei Enden: Genossenschaft, Razzia oder Nordlinie |

Schon in Teil 1 zählen Entscheidungen: was aus Siggi, dem Dieb, wird und was mit Dierk Stang passiert. Dazu kommen drei Zwischenspiele, die man auch verpassen kann:

| Zwischenspiel | Wann | Folge |
|---|---|---|
| Freitags um vier | nach Auftrag 2 | ein Umschlag für den Wachführer; wer ihn abliefert, trifft nachts am Hafen eine Wache weniger |
| Stillstand | nach Auftrag 4 | ein Streik; bei Erfolg fehlen Rolvering in der Sturmnacht seine Leute |
| Schwarz, sagt er | nach Auftrag 6 | was Kapitän Bohlen versteckt; ändert Sturmnacht und Gespräch an Bord |

Nach dem Schluss hat jedes Ende sein eigenes Nachspiel: „Erster Arbeitstag“ (Genossenschaft), „Der letzte Umschlag“ (Wache, mit Ermittlung) oder „Stuhl mit Aussicht“ (Nordlinie, mit einer letzten Gelegenheit zur Umkehr).

## Dritter Teil: Kaltes Wasser

Er beginnt nach jedem der drei Nachspiele. Swantjes Vater ist mit der „Swantje Marie“ auf die Mole gelaufen, aber nicht, weil das Feuer aus war.

| Kapitel | Öffnet sich nach | Was davon abhängt |
|---|---|---|
| Sechs Meter tief | Nachspiel | Tauchgang zum Wrack; wer das Logbuch bekommt |
| Die andere Lampe | Sechs Meter tief | belauschen oder kämpfen; Lampe mitnehmen, zerstören oder präparieren |
| Harms hält Kurs | Sechs Meter tief | wen du bei der Bürgermeisterwahl unterstützt (auch dich selbst); Plakate und Rede |
| Der Mann mit dem Knie | Die andere Lampe | wem Pohl seine Aussage macht |
| Nacht der Stimmen | beide davor | gestohlene Wahlurne: abliefern, fälschen oder versenken |
| Feuer an, Feuer aus | Nacht der Stimmen | Schiff retten oder Harms stellen; mit Freunden geht beides |

Wer am Ende regiert, wird aus Ruf, Rede, Beweisen und Urne gerechnet. Es gibt vier mögliche Bürgermeister, und die Preise, das Gerede und die Tageseinnahmen richten sich danach.

**Abende mit Freunden** (freiwillig): Angeln mit Hauke, Streife mit Tietje, die Schlagzeile mit Inken, die Glocke mit Swantje. Hauke und Tietje helfen dafür in der Sturmnacht.

**Ruf:** Hafenleute, Stadtwache, Nordlinie und Bote merken sich, was du tust. Davon hängen Ladenpreise, Gerede auf der Straße, Schlagzeilen, Anrufe, Kontrollen, die Dauer der Fahndung und Hinterhalte ab.

**Besitz:** Vier Läden kann man kaufen, ausbauen und bei Überfällen verteidigen. Sie bringen jeden Tag Taler.

## Bewegung und Personen (Version 0.6)

- **Laufen, Drehen, Springen, Schleichen** sind neu: Füße bleiben beim Auftreten stehen, der Körper dreht mit Schwung, jeder Haltungswechsel gleitet
- **Autotüren** gehen auf und zu, die Figur steigt sichtbar ein und aus; besetzte Wagen: erst Tür auf, dann Fahrer heraus
- **Waffen** werden mit beiden Händen gehalten, die Flinte an der Schulter
- **Tauchen** überall im tiefen Wasser, mit Luftvorrat, Lichtspiel und gedämpftem Ton
- **Personen:** Haut mit Poren und weichem Licht, feuchte Augen, Strähnen im Haar, Stoffstruktur, Verschattung an Kinn, Kragen und Achseln; 31 wichtige Gesichter in doppelter Auflösung

## Ausrüstung und Figur

- **Fähigkeiten** (Ausdauer, Kraft, Schießen, Fahren, Schleichen) wachsen durch Tun, je zehn Stufen
- **Talente:** neun Stück, bezahlt mit Punkten aus Aufträgen und Stufen
- **Waffen:** Fäuste, Brecheisen, Schlagholz, Pistole, Revolver, Doppelflinte, Leuchtpistole; Schusswaffen lassen sich mit Magazin, Lauf und Griffstück umbauen
- **Schutzweste** in zwei Stärken, zu sehen als blauer Bogen an der Minikarte
- **Autos:** sieben Modelle zu kaufen, drei davon neu (Admiral 58, Dünenfuchs, Sturmvogel GT); Motor, Bremsen, Reifen, Verstärkung und Lack; ein Anruf bringt den Wagen
- **Aussehen:** zwölf Figuren, freie Farben für Oberteil, Hose, Schuhe und Haare, fünf Rucksäcke oder keiner

## Meine Annahmen, die du ändern kannst

- Stadtname Haversund, Hauptfigur Mika Reents mit vier Aussehen zur Wahl
- Ton der Geschichte: trockener norddeutscher Humor, kein Blut, Gegner gehen k. o.
- keine Sprachaufnahmen: Untertitel mit Sprechlauten
- Geld heißt Taler, Kaffee heilt
- Schwierigkeit Leicht, Normal oder Schwer, jederzeit umstellbar

## Was danach käme

1. Rückmeldung vom Mac: Bildrate, Controller, Lautstärke, Lesbarkeit am Fernseher
2. Tempo, Kamera und Schwierigkeit nach deinem Gefühl nachstellen
3. Mehr Leben in den Hinterhöfen, weitere Räume und Nebenaufträge
