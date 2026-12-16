<div align="center">

# GRAVEBOUND

**A dark-fantasy action roguelite about a lich, a cursed Ring, and a dungeon that keeps remembering.**

Godot 4.7.2 · GDScript · 2D pixel art · Keyboard + Controller · Web export included

[Gameplay](#screenshots) · [Features](#features) · [How to play](#how-to-play) · [Run it](#run-it) · [Tests](#tests)

</div>

---

## What is Gravebound?

You are a lich breaking out of the underworld — and the Ring you wear has a memory.

**Gravebound** is a fast top-down action roguelite. Each run takes you through three seeded maze floors of
branching rooms, shrines, treasure and elites, ending in a boss room. Between floors you draft boons with
rarity and stack limits, build your three spell slots from nine spell variants, and grow permanent
meta-upgrades at the hub with the essence you bank.

Die, and the **Ring stays on the floor where you fell**. The next bearer begins there. Defeat the final boss,
and the Ring is cast back to the top of the dungeon — and the next **cycle** (New Game+) begins, with
stronger enemies and richer essence.

<div align="center">

![Gameplay](docs/screenshots/game_combat.png)

</div>

## Screenshots

| | |
| --- | --- |
| ![Hub](docs/screenshots/hub.png) **Hub — choose a run, spend essence, see where the Ring rests** | ![Bearer select](docs/screenshots/bearer_select.png) **Pick your bearer (class)** |
| ![Boon select](docs/screenshots/boon_select.png) **Draft boons — rarity, stacks, reroll for souls** | ![Spell select](docs/screenshots/spell_select.png) **Build your spell loadout** |
| ![Upgrade menu](docs/screenshots/upgrade_menu.png) **Capped meta-upgrades (Lv x/5, rising cost)** | ![Pause menu](docs/screenshots/pause_menu.png) **Pause menu (Esc / Start / button)** |

## Features

### Combat
- **Blink teleport dash** — passes *through* enemies, grants i-frames, and strikes anything along the path.
- **Three spell slots, nine variants**: Bolt (Bone Bolt / Scattershot / Piercing Lance), Drain
  (Life Drain / Blood Nova / Crimson Siphon), Summon (Raise Dead / Bone Host / Bone Archer).
- **Minions** fight for you, and you can **sacrifice** one (`F` / `LB`) to heal.
- **6 enemy behaviours** (melee husk, ranged shambler, tank warden, charging stalker, orbiting leech,
  fast reaver) with an **elite** variant, plus three distinct bosses — the Ossuary Warden, the Crypt
  Sovereign and the Dread Regent — each with phases, summons, charges, rings and teleports.
- Room types: **combat, elite, shrine, treasure, boss, start**, with timed spike traps, torches, pillars
  and procedural pixel art for every floor.

### Roguelike progression (v1.1)
- **19 boons** with **rarity** (common / rare / epic) and **stack limits**:
  - Common boons stack up to 3, rares up to 2, epics are unique.
  - Weighted draft (60 / 30 / 10), rarity-coloured cards, stack counters, and a **15-soul reroll**.
- **4 bearers (classes)**: The Lich (balanced), The Knight (bulwark), The Pyromancer (spellcaster) and
  The Rogue (skirmisher) — each with their own stats and playstyle for the whole run.
- **8 meta-upgrade tracks, each capped at 5 levels**, with costs rising by 25 essence per level.
  The upgrade menu shows `Lv x/5` and `MAX` on finished tracks.

### The Ring
- **The Ring remembers the floor.** Death (or abandoning) keeps the Ring on that floor; the next run can
  start from the deepest floor reached — skipped floors grant extra boon picks — or you can choose to start
  from Floor 1.
- **New Game+ cycles.** After the final boss, the Ring falls back to Floor 1 and the dungeon enters the next
  cycle: +25% enemy and boss HP/damage and +25% essence banked per cycle.
- **Essence banking**: souls collected in a run are banked at the end of every floor, multiplied by
  meta-upgrades, the Grave Tithe boon and the cycle bonus.

### Presentation & input
- Procedural pixel art (48 generated PNG assets), synthesized sound effects (no audio files), particles,
  damage numbers, soul popups, hit flashes, screen shake, minimap with explored/adjacent rooms.
- **Controller support** out of the box: left stick / D-pad move, A attack, B blink, X/Y/RB spells,
  LB sacrifice, Start pause; menus navigate with the D-pad and A.
- Pause menu via `Esc`, `Start`, or the on-screen pause button with Resume / Restart Floor / Abandon Run.
- **Web build**: the game ships with an HTML5 export preset (`build/`).

## How to play

| Action | Keyboard | Controller |
| --- | --- | --- |
| Move | `W A S D` | Left stick / D-pad |
| Attack (melee) | `J` | `A` |
| Blink teleport | `Space` | `B` |
| Spell 1 (Bolt) | `Q` | `X` |
| Spell 2 (Drain) | `E` | `Y` |
| Spell 3 (Summon) | `R` | `RB` |
| Sacrifice minion (heal) | `F` | `LB` |
| Pause | `Esc` | `Start` |
| Pick boon cards | `1` `2` `3` | D-pad + `A` |
| Reroll boons | `R` | D-pad to button + `A` |
| Pick bearer | `1`–`4` | D-pad + `A` |

**Loop:** Hub → Bearer → Spells → Floor 1 maze → boss → Boon draft → Floor 2 → boons → Floor 3 → Dread Regent
→ Cycle +1. On death, the Ring stays where you fell and your essence is banked.

**Tips**
- Clear every room before moving on — doors only open when a room is cleared (shrine/chest rooms need you to
  use them first).
- Blink through an enemy to strike it while dodging; it has i-frames.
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

A prebuilt HTML5 export is in `build/` when built locally (ignored by git); CI uploads it as an artifact.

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
| `ComplexityTest` | boon stacks & limits, rarity rollout, spell variants, minions, sacrifice, room types |
| `RingTest` | Ring floor persistence, start-floor + extra boon picks, cycle scaling, cycle reset, banking |
| `BearerTest` | each bearer's baseline stats/modifiers, new boon modifiers, kill-heal, bearer select |
| `InventoryTest` | content counts (enemies, bearers, boons, upgrades, bosses, spell variants) |
| `PolishTest` | all assets load, blink through enemies, crits, ranged AI, bosses, room locks, UI scenes |
| `DungeonTest` | maze sizes, connectivity, symmetry, boss isolation, lazy room instantiation |
| `RunTest` | boss kill, boss room lock, floor-3 win transition |
| `InputTest` | keyboard + gamepad bindings, UI navigation bindings, pause/resume |
| `FullRunTest` (×3) | full floor walk start → boss for floors 1, 2 and 3 |

The last local run on 2026-12-17: **all tests pass** — see [VERIFY_REPORT.md](VERIFY_REPORT.md).

## Project layout

```
autoloads/      SaveManager (save, upgrades, Ring, cycles), RunState (bearers, boons, spells),
                RoomGenerator (seeded mazes, enemy data), Combat, UIManager, Controls, Sfx, Fx, PrioConfig
scripts/        Player, Enemy, Boss, Minion, Projectile, Room, Floor, HUD, Hub, UpgradeMenu,
                BearerSelect, BoonSelect, SpellSelect, PauseMenu, Win, Lose, Minimap
scenes/         Main, Hub, Floor, Room, Player, Enemy, Boss, ... and the test scenes
assets/         Generated pixel art (tools/gen_art.py → 48 PNGs)
tools/          gen_art.py, shots.gd (screenshot generator), run_tests.sh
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

Suggested repo description: *"A dark-fantasy action roguelite about a lich, a cursed Ring that remembers
every floor, and New Game+ cycles — built with Godot 4."*

## Credits & license

- **Concept, direction, playtesting:** SirSobhan0
- **Design, code, generated art, synthesized audio, docs:** Hermes Agent (Nous Research)
- **Original "Necromancy Ring" idea** (persistent Ring floors, NG+ cycle reset) by SirSobhan0

MIT © 2026 SirSobhan0 and Hermes Agent (Nous Research) — see [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
