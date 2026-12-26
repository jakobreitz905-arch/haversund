# Arbeitsregeln für Claude

Haversund ist ein 3D-Open-World-Spiel in Godot 4.8 (GDScript, Forward Plus). Aufbau, Befehle und Prüfungen stehen in `docs/TECHNIK.md`, der Stand in `docs/PLAN.md`.

## Pflicht vor jeder Aufgabe

Bevor du planst, Code schreibst oder Dateien änderst:

1. **Skills prüfen:** Suche in `.claude/skills/` die passenden Game-Dev-Skills und lies ihre `SKILL.md` vollständig. Lies auch die `references/`, auf die sie für deine Aufgabe verweist.
2. **Subagents prüfen:** Sieh in `.claude/agents/` nach, welche Agents zuständig sind, und setze sie ein.
3. **Workflows prüfen:** Sieh in `.claude/commands/` nach, ob ein Ablauf zur Aufgabe passt, und folge seinen Schritten samt Freigaben.
4. **Auswahl nennen:** Sag in einer Zeile, was du anwendest. Passt nichts, sag auch das.

Wende die Regeln der gewählten Skills, Agents und Workflows strikt an. Überspringe keinen Schritt stillschweigend: Geht einer hier nicht, nenne ihn und den Grund. Wechselt die Aufgabe, prüfe neu.

## Skills finden

Viele Game-Skills liegen eine Ebene tiefer in Kategorie-Ordnern und fehlen deshalb womöglich in der automatischen Skill-Liste. Verlass dich nicht auf die Liste, sondern suche im Dateisystem und öffne die Datei direkt:

```bash
find .claude/skills -name SKILL.md | grep -i <stichwort>
```

| Aufgabe | Zuerst lesen (unter `.claude/skills/`) |
|---|---|
| Jede Änderung an GDScript | `godot-patterns`, `godot/godot-gdscript` |
| Szenen, Nodes, Signale, Ressourcen | `godot/godot-nodes-scenes`, `godot/godot-signals-groups`, `godot/godot-resources` |
| 3D-Welt, Licht, Aussehen | `godot/godot-3d-essentials`, `disciplines/game-visuals` |
| Bewegung, Fahrzeuge, Kollision | `godot/godot-physics`, `disciplines/physics-tuning` |
| Kampf, Treffer, Spielgefühl | `disciplines/game-feel`, `genres/fps-shooter` (Fernkampf) |
| Kamera | `disciplines/camera-systems` |
| Steuerung, Controller | `disciplines/input-systems` |
| Gegner, Passanten, Verkehr | `disciplines/game-ai`, `disciplines/ai-behavior-trees-utility-ai` |
| Figuren, Animation | `godot/godot-animation` |
| Shader | `godot/godot-shaders`, `disciplines/shader-programming` |
| Ton, Musik | `godot/godot-audio`, `disciplines/audio-design` |
| HUD, Menüs | `godot/godot-ui-control`, `disciplines/game-ui-ux` |
| Aufträge, Gespräche, Stadt | `disciplines/dialogue-systems`, `disciplines/level-design` |
| Speichern | `disciplines/save-systems` |
| Bildrate | `disciplines/performance-optimization` |
| Neue Bausteine | `disciplines/create-game-assets` |
| Tests | `godot-testing`, `godot/godot-gdscript-headless-testing` |
| Mac-Ausgabe | `godot/godot-export` |

Die Tabelle ist ein Einstieg, keine vollständige Liste. Skills für andere Engines (Unity, Unreal, Roblox, Web) gelten hier nicht.

## Subagents

| Wann | Agent |
|---|---|
| Nach jeder Änderung an GDScript | `gdscript-reviewer` |
| Nach Änderungen an `werkzeuge/stadtbau/` (C++) | `cpp-reviewer` |
| Nach Änderungen an `werkzeuge/pipeline/` (Python) | `python-reviewer` |
| Große oder unklare Vorhaben | `planner`, `architect` |
| Bildrate und Speicher | `performance-optimizer` |

Behebe ernste Befunde, bevor du die Aufgabe als fertig meldest.

## Workflows

| Aufgabe | Ablauf |
|---|---|
| Neue Funktion | `/orch-add-feature` |
| Bestehendes Verhalten ändern | `/orch-change-feature` |
| Fehler beheben | `/orch-fix-defect` |
| Umbau ohne neues Verhalten | `/orch-refine-code` |
| Nur planen | `/plan` |
| Änderungen durchsehen | `/code-review` |

## Bei Widersprüchen

Es gilt diese Reihenfolge: Anweisung des Nutzers, diese Datei, `docs/TECHNIK.md` und der vorhandene Code, dann Skills, Agents und Workflows. Nenne den Widerspruch, wenn du deshalb von einer Skill-Regel abweichst.

## Vor dem Fertigmelden

- Nach Änderungen an Skripten oder Shadern `werkzeuge/skripte/pruef.sh` laufen lassen, dazu die passenden Teile von `werkzeuge/skripte/pruefung.sh` (Liste in `docs/TECHNIK.md`).
- `stadt/` wird erzeugt. Nicht von Hand ändern, sondern `werkzeuge/stadtbau/` anpassen und neu bauen.
- Ehrlich melden, was geprüft ist und was nicht. Bildrate, Controller und Klang lassen sich nur auf dem Mac beurteilen.
