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

Jeder Skill liegt direkt unter `.claude/skills/<name>/SKILL.md`. Lege keine Kategorie-Ordner an, sonst lädt Claude Code die Skills nicht automatisch. Fehlt ein Skill in der automatischen Liste, suche im Dateisystem und öffne die Datei direkt:

```bash
find .claude/skills -name SKILL.md | grep -i <stichwort>
```

| Aufgabe | Zuerst lesen (unter `.claude/skills/`) |
|---|---|
| Jede Änderung an GDScript | `godot-patterns`, `godot-gdscript` |
| Szenen, Nodes, Signale, Ressourcen | `godot-nodes-scenes`, `godot-signals-groups`, `godot-resources` |
| 3D-Welt, Licht, Aussehen | `godot-3d-essentials`, `game-visuals` |
| Bewegung, Fahrzeuge, Kollision | `godot-physics`, `physics-tuning` |
| Kampf, Treffer, Spielgefühl | `game-feel`, `fps-shooter` (Fernkampf) |
| Kamera | `camera-systems` |
| Steuerung, Controller | `input-systems` |
| Gegner, Passanten, Verkehr | `game-ai`, `ai-behavior-trees-utility-ai` |
| Figuren, Animation | `godot-animation` |
| Shader | `godot-shaders`, `shader-programming` |
| Ton, Musik | `godot-audio`, `audio-design` |
| HUD, Menüs | `godot-ui-control`, `game-ui-ux` |
| Aufträge, Gespräche, Stadt | `dialogue-systems`, `level-design` |
| Speichern | `save-systems` |
| Bildrate | `performance-optimization` |
| Neue Bausteine | `create-game-assets` |
| Tests | `godot-testing`, `godot-gdscript-headless-testing` |
| Mac-Ausgabe | `godot-export` |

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
