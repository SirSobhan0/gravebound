<div align="center">

# GRAVEBOUND

**A dark-fantasy action roguelite about a cursed Ring, the mortals it wears, and a dungeon that keeps remembering.**

Godot 4.7.2 · GDScript · 2D pixel art · Keyboard + Controller · Web export included

[Gameplay](#screenshots) · [Features](#features) · [How to play](#how-to-play) · [Run it](#run-it) · [Tests](#tests)

</div>

---

## What is Gravebound?

You are the **Ring** — a cursed necromantic artifact lost in a dungeon. Every run begins when a random mortal picks you up. They start as an ordinary human with **one skill**; kills feed the Ring, the Ring levels, opens new skill slots, grants boons — and slowly turns its wearer into a lich.

**Gravebound** is a fast top-down action roguelite. Each run takes you through **five** seeded maze floors of branching rooms, shrines, altars, libraries and elites, ending in a boss room. Every floor from the second on carries a random **Omen** that twists the rules. Between floors you draft boons with rarity and stack limits, and grow permanent meta-upgrades at the hub with the essence you bank.

Die, and the **Ring stays on the floor where you fell**. The next mortal begins there. Defeat the final boss, and the Ring is cast back to the top of the dungeon — and the next **cycle** (New Game Plus) begins, with stronger enemies and richer essence.

<div align="center">

![Gameplay](docs/screenshots/game_combat.png)

</div>

## Screenshots

| | |
| --- | --- |
| ![Hub](docs/screenshots/hub.png) **Hub — start a run, spend essence, see where the Ring rests** | ![Bearer](docs/screenshots/bearer_select.png) **The Ring chooses a random mortal** |
| ![Boon select](docs/screenshots/boon_select.png) **Draft boons — rarity, stacks, reroll for souls** | ![Skill draft](docs/screenshots/spell_select.png) **Ring levels open skill branches** |
| ![Upgrade menu](docs/screenshots/upgrade_menu.png) **Capped meta-upgrades (Lv x/5, rising cost)** | ![Pause menu](docs/screenshots/pause_menu.png) **Pause menu (Esc / Start / button)** |

*(Captures are from an earlier build; screens may show the pre-rework selection screens.)*

## Features

### Combat
- **Blink teleport dash** — passes *through* enemies, grants i-frames, and strikes anything along the path.
- **One starting skill, four slots earned:** a fresh mortal knows only their class's starting skill. Ring levels 2, 4 and 6 open the remaining slots (Q / E / R / T).
- **7 skill schools, 46 skills:** Bone (bolts, volleys, lances, bursts, four summon skills), Blood (life drain, blood nova, crimson siphon, soul rend, blood tide), Iron (shield bash, ground slam, iron lance, war hammer, bulwark), Ember (ember bolt, cinder fan, flame lance, firestorm, ember nova), Shadow (shadow dart, night volley, umbral rend, shade burst, void lance), Hunt (arrow, triple shot, piercing arrow, fang rush, hunter's mark), Holy (smite, radiance, judgment, sanctuary, holy lance). **7 apex skills** — Army of the Dead, Crimson Cathedral, Titan's Fall, Pyre, Nightfall, Volley of Fangs, Rapture — only enter the draft once the Ring reaches level 6.
- **Summons fixed:** raised minions follow you when the room is quiet, only fight enemies in the active room, walk into the next room with you, and obey the minion cap (2 base, +1 per Legion). Sacrifice one (`F` / `LB`) to heal.
- **Starting parties:** deeper runs bring companions who spawn with you, follow, fight, show name tags and stay dead if they fall.
- **9 enemy behaviours** (melee husk, ranged shambler, tank warden, charging stalker, orbiting leech, fast reaver, exploding Cinder Bomber, healing Choir Acolyte, dividing Grave Splitter) with an **elite** variant that may carry an affix — **Frenzied** (+40% speed, +10% damage), **Warded** (35% damage reduction) or **Volatile** (explodes on death). Five bosses — Ossuary Warden, Crypt Sovereign, Dread Regent, Silent Choir (spirals, teleports, acolyte summons) and Grave Devourer (charges, ring bursts, bomber summons) — each with two phases.
- **Room types:** start, combat, elite, shrine (heal 35%), treasure (souls + HP, spikes), **blood altar** (pay 18% max HP for a boon draft), **library** (free skill draft; the Ring's **Echo** — the last skill of a previous bearer — is offered first), **cursed chest** (25 souls, springs an ambush), boss. Doors stay locked until cleared.
- **Floor Omens:** floors 2–5 roll one of six modifiers for the whole floor — Blood Moon (enemies +20% speed/damage), Iron Hide (+30% enemy HP), Soul Tide (+50% souls), Silence (skill cooldowns +25%), Frenzy (you attack 15% faster, enemies hit 15% harder) or Grave Wind (+50% Ring XP). Shown in the floor banner and HUD.
- **Ring Echoes:** when a bearer falls, the Ring remembers their most recently learned skill; a later bearer can recover it in a Library room.

### The Ring & progression (v1.2–v1.3)
- **Nine random bearers.** The Ring draws its wearer at random: Lich, Knight, Pyromancer, Rogue, Ranger, Cleric, Barbarian, Wretch or Duelist. No picking — the Ring chooses and reveals the mortal, their school and starting skill.
- **Human to lich.** Ring level 3: Marked. Level 5: Hollowed. Level 7: Lich. The sprite, aura and palette change as the Ring consumes its bearer.
- **Ring leveling.** Kills grant 10 Ring XP (20 for elites). Each level grants +4 max HP, +1 attack and +2% skill power; the Ring caps at level 10.
- **Skill branches.** Each slot unlock drafts three skills from the bearer's own school — the branch grown from the random starting skill. No skill is offered from another school.
- **Boon drafts.** Ring levels 3, 5 and 8 grant a free boon draft mid-run; floors also offer one between rooms. **26 boons** with rarity (common / rare / epic) and **stack limits** (common ×3, rare ×2, epic unique), weighted draft (60/30/10) and a **15-soul reroll**. New in v1.3: Vampiric Rite (skill lifesteal), Blink Shock (blink bursts), Undying (cheat death once per floor), Minion Lord (+30% minion damage/+20% HP), Haste.
- **8 meta-upgrade tracks, each capped at 5 levels**, with costs rising by 25 essence per level. The upgrade menu shows `Lv x/5` and `MAX` on finished tracks.

### The Ring's memory
- **The Ring remembers the floor.** Death (or abandoning) keeps the Ring on that floor; the next run can start from the deepest floor reached (floors 1–5) — skipped floors grant extra boon picks — or you can choose to start from Floor 1.
- **New Game+ cycles.** After the fifth boss, the Ring falls back to Floor 1 and the dungeon enters the next cycle: +25% enemy and boss HP/damage and +25% essence banked per cycle.
- **Essence banking**: souls collected in a run are banked at the end of every floor, multiplied by meta-upgrades, the Grave Tithe boon and the cycle bonus.

### Presentation & input
- Procedural pixel art (generated PNGs, no external assets), synthesized sound effects (no audio files), particles, damage numbers, soul popups, hit flashes, screen shake, minimap with explored/adjacent rooms.
- **Controller support** out of the box: left stick / D-pad move, A attack, B blink, X/Y/RB/Back skills, LB sacrifice, Start pause; menus navigate with the D-pad and A.
- Pause menu via `Esc`, `Start`, or the on-screen pause button with Resume / Restart Floor / Abandon Run / Mute. `M` mutes.
- **How to Play** overlay at the hub.
- **Web build**: the game ships with an HTML5 export preset (`build/`).

## How to play

| Action | Keyboard | Controller |
| --- | --- | --- |
| Move | `W A S D` | Left stick / D-pad |
| Attack (melee) | `J` | `A` |
| Blink teleport | `Space` | `B` |
| Skill 1 | `Q` | `X` |
| Skill 2 | `E` | `Y` |
| Skill 3 | `R` | `RB` |
| Skill 4 | `T` | `Back` |
| Sacrifice minion (heal) | `F` | `LB` |
| Pause | `Esc` | `Start` |
| Pick reward card | `1` `2` `3` | D-pad + `A` |
| Reroll boons | `R` | D-pad to button + `A` |
| Mute sound | `M` | — |

**Loop:** Hub → the Ring picks a random mortal → Floor 1 maze → kills level the Ring (stats, skill slots, boon drafts, human → lich) → boss → Boon draft → Floor 2 → Floor 3 → Floor 4 → Floor 5 boss (Grave Devourer) → Cycle +1. Floors 2–5 each carry a random Omen. On death, the Ring stays where you fell and your essence is banked.

**Tips**
- Clear every room before moving on — doors only open when a room is cleared (shrine/chest rooms need you to use them first).
- Blink through an enemy to strike it while dodging; it has i-frames.
- Your first Ring level comes after two kills — the second skill slot follows fast. Choose branches that cover what your starting skill lacks.
- Rerolls cost 15 souls — souls are banked at the end of each floor, so consider what you want to carry.

## Run it

Requires **Godot 4.7.2** (standard build, not .NET).

```bash
# Play from source
godot --path .

# Or run a single scene directly
godot --path . res://scenes/Hub.tscn
```

**Web build**

```bash
# Export (needs the 4.7.2 export templates installed)
godot --headless --path . --import
godot --headless --path . --export-release "Web" build/index.html

# Serve it locally
python3 -m http.server 8000 --directory build
# open http://localhost:8000
```

A prebuilt HTML5 export is in `build/`; CI uploads it as an artifact.

**Save file**: `user://gravebound_save.json` (Linux: `~/.local/share/godot/app_userdata/Gravebound/`).

## Tests

Every system has a headless test scene under `tests/` and `scenes/*Test.tscn`:

```bash
tools/run_tests.sh          # runs the full suite (all test scenes + FullRunTest for floors 1-3)
```

| Test | What it covers |
| --- | --- |
| `CombatTest` | kill rewards, damage, projectile mask, minion groups |
| `EconomyTest` | essence persistence, capped upgrades (`Lv x/5`, rising cost, `MAX`), stats applied, soul bonus |
| `ComplexityTest` | boon stacks & limits, skill effects by branch, minion caps, sacrifice, room types, reward screens |
| `VariantsTest` | school branches, Grave Volley / Soul Rend / Grave Colossus, party spawn + death, mute, help overlay |
| `RingTest` | Ring floor persistence, Ring leveling (stats, slots, boon drafts), human → lich forms, cycle scaling, banking |
| `BearerTest` | all 9 bearers and their starting skills/schools, random roll variety, reveal screen, boon modifiers |
| `InventoryTest` | content counts (enemies, bearers, schools, skills, boons, upgrades, bosses, omens) |
| `PolishTest` | all assets load, blink through enemies, crits, ranged AI, bosses, room locks, UI scenes |
| `DungeonTest` | maze sizes (12/15/20/24/30), connectivity, symmetry, omens, boss isolation, lazy rooms |
| `RunTest` | boss kill, boss room lock, floor-5 win transition |
| `InputTest` | keyboard + gamepad bindings (incl. 4th skill), UI navigation bindings, pause/resume |
| `FullRunTest` (×5) | full floor walk start → boss for floors 1 through 5 |
| `DeepTest` | omens, new enemies (bomber, acolyte, splitter), elite affixes, apex skills, new boons, altar/library/cursed rooms, echo inheritance, floor 4 load |

Latest local run on 2026-12-17: **all test scenes pass** (including all five full-floor runs).

## Project layout

```
autoloads/      SaveManager (save, upgrades, Ring floor, cycles), RunState (bearers, Ring leveling,
                skills & schools, boons, party), RoomGenerator (seeded mazes, enemy data),
                Combat, UIManager, Controls, Sfx, Fx, PrioConfig
scripts/        Player, Enemy, Boss, Minion (summons + party), Projectile, Room, Floor, HUD, Hub,
                UpgradeMenu, BearerSelect (random reveal), BoonSelect, SpellSelect (skill draft),
                PauseMenu, HelpMenu, Win, Lose, Minimap
scenes/         Main, Hub, Floor, Room, Player, Enemy, Boss, ... and the test scenes
assets/         Generated pixel art (tools/gen_art.py)
tools/          gen_art.py, shots.gd (screenshot generator), run_tests.sh, export_web.sh
tests/          Headless test scripts (scenes/<Name>Test.tscn)
docs/           Screenshots for this README
.github/        CI: headless tests + web export artifact
```

## Publishing to GitHub

The repository is ready to push:

```bash
gh repo create gravebound --public --source=. --remote=origin --push
# or
git remote add origin git@github.com:<you>/gravebound.git && git push -u origin main
```

Suggested repo description: *"A dark-fantasy action roguelite about a cursed Ring that remembers every floor, wears random mortals, and turns them into liches — built with Godot 4."*

## Credits & license

- **Concept, direction, playtesting:** SirSobhan0
- **Design, code, generated art, synthesized audio, docs:** Hermes Agent (Nous Research)
- **Original "Necromancy Ring" idea** (persistent Ring floors, NG+ cycle reset) by SirSobhan0

MIT © 2026 SirSobhan0 and Hermes Agent (Nous Research) — see [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
