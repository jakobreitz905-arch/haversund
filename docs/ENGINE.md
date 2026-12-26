# Warum Godot? Engine-Vergleich

Stand: 27. Dezember 2026. **Empfehlung: bei Godot 4.8 bleiben.**

Maßstab sind die Vorgaben aus `PLAN.md`: MacBook Air M3 mit 16 GB und ohne Lüfter, Switch Pro Controller, mindestens 30 FPS am Fernseher, native Mac-App. Dazu kommt die Arbeitsweise: Claude baut und prüft auf einem Linux-Rechner ohne Grafikkarte.

| Engine | Dafür | Dagegen | Urteil |
|---|---|---|---|
| **Godot 4.8** | Läuft auf dem Ziel-Mac (Zwischenstand: 90 FPS auf „Hoch“). Alles liegt als Text vor, Testspieler und Prüfungen laufen ohne Bildschirm. Mac-App entsteht unter Linux. Frei, ohne Konto. | Weniger fertige Open-World-Technik, vieles ist selbst gebaut | bleibt |
| **Unreal 5** | Beste Grafik, viel Open-World-Technik ab Werk | Epic empfiehlt für den Mac 32 GB, 16 GB sind das Minimum. Mac-Apps müssen auf einem Mac gebaut werden. Blueprints sind Binärdateien, die Claude schlecht bearbeiten kann. | passt nicht zum Gerät |
| **Unity 6** | Ausgereift, gute Mac-Unterstützung, großer Asset-Store | Braucht Konto und Lizenz, auch für automatische Läufe. Kein Vorteil, der einen Neubau aufwiegt. | möglich, lohnt nicht |
| **three.js / Web** | Startet im Browser | Mehr Last bei dieser Stadtgröße, Speichergrenzen im Browser, keine native App | passt nicht |
| **Bevy** | Schnell, reiner Code | Kein fertiger Editor, Schnittstellen ändern sich oft, vieles müsste neu entstehen | passt nicht |

Die Punkte zu Unity, Web und Bevy sind eine Einschätzung. Gemessen wurde nur Godot.

## Was ein Wechsel kosten würde

- **Neu schreiben:** rund 6.900 dichte Zeilen Spiel-Logik (590 KB), 680 Zeilen Shader, 1.200 Zeilen Testspieler und Prüfungen
- **Umbauen:** Ausgabe des Stadtbaus, denn die fertige Stadt liegt in Godot-Formaten (`.res`, `.scn`)
- **Bleibt nutzbar:** Texturen, Töne, Geschichte, Dialogtexte und der Rechenkern des Stadtbaus

## Wann neu entscheiden?

- Das Spiel hält auf dem Mac trotz Optimierung keine 30 FPS.
- Es soll auf eine Konsole.
- Das Zielgerät wird ein deutlich stärkerer Rechner und fotorealistische Grafik das Ziel.
