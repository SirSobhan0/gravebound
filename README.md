<div align="center">

# GRAVEBOUND

**A dark-fantasy action roguelite about a cursed Ring, the mortals it wears, and a dungeon that keeps remembering.**

Godot 4.7.2 · GDScript · 2D pixel art · Keyboard + Controller · Web, Linux and Windows builds

</div>

---

## Download & play

Grab the latest build from the **[Releases](https://github.com/SirSobhan0/gravebound/releases/latest)** page:

| Build | File | How to run |
| --- | --- | --- |
| Web (any OS, phone friendly) | `gravebound-web.zip` | Unzip, serve the folder (`python3 -m http.server 8000`), open `http://localhost:8000/` |
| Linux x86_64 | `gravebound-linux-x86_64.zip` | Unzip, `chmod +x gravebound.x86_64`, run it next to `gravebound.pck` |
| Windows x86_64 | `gravebound-windows-x86_64.zip` | Unzip, run `gravebound.exe` next to `gravebound.pck` |

`docs/PLAYING.txt` (also bundled in every zip) has the full run and controls guide.

## What is Gravebound?

You are the **Ring** — a cursed necromantic artifact lost in a dungeon. Every run begins when a random mortal picks you up. Mortals are fragile and born with a fixed number of **skill buttons**; kills feed the Ring, the Ring levels, fills those buttons with class skills, grants boons and relics — and slowly turns its wearer into a lich.

The dungeon runs **100 floors across five acts** (The Shallows, The Ossuary, The Choir, The Abyss, The Endless Crypt). Every floor is a seeded maze of branching rooms, shrines, altars, libraries, elites and a boss, and floors 2+ carry a random **Omen** that twists the rules. Die, and the **Ring stays on the floor where you fell** — the next mortal begins there. Beat Floor 100 and the Ring falls back to Floor 1, starting a deadlier **cycle** (New Game Plus).

<div align="center">

![Gameplay](docs/screenshots/game_combat.png)

</div>

## Features

### Mortals & the Ring
- **12 random bearers** with their own generated sprite, palette, weapon and attack style: Lich, Knight, Pyromancer, Rogue, Ranger, Cleric, Barbarian, Wretch, Duelist, Necromancer, Sorcerer, Berserker. The Ring chooses; you do not.
- **Born skill buttons — the limit the Ring cannot raise.** A mortal is born with a floor-scaled number of skill slots (1 on Floors 1–19, 2 on 20–39, 3 on 40–59, 4 on 60–79, 5 on 80–99, 6 on Floor 100), shifted by class tendency (rogue/duelist/ranger/sorcerer/necromancer +1, berserker −1) and a **mutation**: 22% for +1 slot and +1 starting skill, 5% for +2. Those slots are your actual buttons from the first frame — the HUD shows only that many, keys beyond them do nothing, and the Ring can never add more. Ring levels only offer drafts while born buttons are empty.
- **Starting skills are class-only:** the class starting skill, plus one per mutation step, always drawn from the bearer's own tier-1 school skills — never Ring spells.
- **Human → lich:** the body changes at Ring levels 3, 5 and 7 — Mortal → Marked → Hollowed → Lich.
- **Ring levels (1–30):** kills give 10 XP (20 for elites). Each level gives +5 HP, +1.5 attack, +3% skill power; boons drafted at levels 3/5/8/12/16/20/24/28.
- **Starting parties scale with depth:** Floor 1 is a lone mortal (18% chance of one companion); 1 companion from Floor 10, 2 from 25, 3 from 45, 4 from 70, plus one for the Necromancer (party cap 5, 6 with Death March). Companions are nameless and procedural: a random distinct class, 1–2 skills from that class's school (which they cast), and a unique look from **36 generated adventurer portraits** so no two party members match.

### Skills — 8 schools, 58 skills
- Schools: Bone, Blood, Iron, Ember, Shadow, Hunt, Holy, plus **Ring spells** (available to every bearer from Ring level 6): Bind the Dead, Harvest Souls, Ring Pulse, Death Gate, Soul Chains.
- **Skill levels:** drafting a skill you already know refines it to Lv3 — +30% power, −8% cooldown per level, +1 projectile per level on bolt skills. Drafts always offer one refinement when available; the draft screen shows "REFINE Lv1 → Lv2" and the HUD marks upgraded buttons.
- **7 apex skills** (Army of the Dead, Crimson Cathedral, Titan's Fall, Pyre, Nightfall, Volley of Fangs, Rapture) enter the pool at Ring level 6.

### Enemies & bosses
- **15 enemies:** melee, ranged, tank, charger, orbiter, reaver, exploding **Cinder Bomber**, healing **Choir Acolyte**, dividing **Grave Splitter**, teleporting **Mirror Wraith**, **Bone Summoner**, **Iron Juggernaut** (ground slam), **Censer Wraith** (lingering poison smoke), **Bone Ballista** (telegraphed heavy bolts) and **Cinder Thrall** (fast erratic packs). Elites roll Frenzied, Warded or Volatile affixes.
- **7 bosses** cycling every seven floors, each scaling with depth and dropping a relic and an item: Ossuary Warden, Crypt Sovereign, Dread Regent, Silent Choir, Grave Devourer, **Bone Tyrant** (aimed bone fans, charge, thrall servants) and **Ashen Widow** (skittering crossing fans, teleports, brood summons).

### Relics, items, boons & rooms
- **16 unique relics** (non-stacking): Ashen Heart, Grave Lens, Soul Anchor, Iron Ring, Blood Vial, Swift Iron, Bone Crown, Ring Attunement, Legion Seal, Echoing Ring, Hollow Heart, Death March, Cinder Ward, Soul Lantern, Ring of Ruin, Quiet Step. Bosses always drop one; elites 40%, treasure 20%, cursed chests 30%.
- **5 one-use items** (bag of 3, key `G` / `R3`): Health Flask, Soul Bomb, Bone Charm, Ring Shard, Grave Ward.
- **27 boons** with rarity and stack limits, including Grave Binding (kills can raise the slain into your permanent party), Undying, Vampiric Rite, Blink Shock, Minion Lord and Haste.
- **Room types:** start, combat, elite, shrine (heal 35%), treasure (souls, HP, item), blood altar (18% max HP for a boon), library (free skill draft; your Ring Echo comes first), cursed chest (item + ambush), boss. Doors stay locked until cleared.
- **Floor Omens** (floors 2+): Blood Moon, Iron Hide, Soul Tide, Silence, Frenzy or Grave Wind.

### Presentation
- Procedurally generated pixel art and synthesized sound effects — no external asset downloads.
- Class attack styles (heavy / quick / arcane), school-coloured cast rings, blink afterimages, enemy spawn pops, idle bob, windup flashes, lunges and muzzle bursts.
- Minimap, controller support, pause menu, How to Play overlay, full-screen drafts.

## Controls

| Action | Keyboard | Controller |
| --- | --- | --- |
| Move | `W A S D` | Left stick / D-pad |
| Melee attack | `J` | `A` |
| Blink teleport | `Space` | `B` |
| Skill buttons | `Q E R T C V` (only your born buttons) | `X` `Y` `RB` `Back` `LT` `RT` |
| Sacrifice minion (heal) | `F` | `LB` |
| Use item | `G` | `R3` |
| Pick reward card | `1` `2` `3` | D-pad + `A` |
| Reroll draft | `R` (15 souls) | — |
| Pause | `Esc` | `Start` |
| Mute sound | `M` | — |

## Run from source

Requires **Godot 4.7.2** (standard build, not .NET).

```bash
godot --path .                 # play
tools/run_tests.sh             # headless test suite (19 runs)
```

**Export builds** (4.7.2 export templates installed):

```bash
godot --headless --path . --import
godot --headless --path . --export-release "Web" build/index.html
godot --headless --path . --export-release "Linux" dist/linux/gravebound.x86_64
godot --headless --path . --export-release "Windows" dist/windows/gravebound.exe
```

Pushing a `v*` tag runs `.github/workflows/release.yml`, which builds Web, Linux and Windows zips and publishes them as a GitHub Release.

**Save file:** `user://gravebound_save.json` (Linux: `~/.local/share/godot/app_userdata/Gravebound/`).

## Tests

`tools/run_tests.sh` runs 19 headless scenes: Combat, Economy, Save, Complexity, Variants, Ring, Bearer, Inventory, Polish, Dungeon, Run, Input, FullRun ×5 (floors 1–5), Deep and Grand.

| Test | What it covers |
| --- | --- |
| `CombatTest` | kill rewards, damage, projectile mask, minion groups |
| `EconomyTest` | essence persistence, capped upgrades, stats applied, soul bonus |
| `ComplexityTest` | boon stacks & limits, skill effects, minion caps, sacrifice |
| `VariantsTest` | school branches, variants, party spawn/looks/death, mute, help overlay |
| `RingTest` | Ring floor persistence, leveling, born buttons & pick gating, forms, cycle scaling |
| `BearerTest` | 12 bearers, starting skills/schools, random roll, reveal screen |
| `InventoryTest` | content counts (enemies, bosses, schools, skills, boons, look pool) |
| `PolishTest` | all assets load, blink, crits, ranged AI, bosses, room locks, UI scenes |
| `DungeonTest` | maze sizes, connectivity, omens, boss isolation |
| `RunTest` | boss kill, boss room lock, win transition |
| `InputTest` | keyboard + gamepad bindings, UI navigation, pause/resume |
| `FullRunTest` ×5 | full floor walk start → boss for Floors 1–5 |
| `DeepTest` | omens, elite affixes, apex skills, new rooms, echoes |
| `GrandTest` | 100-floor ladder, 7 boss styles, relics, items, Ring spells, raise, skill levels, born-slot matrix & mutation, party looks, new enemies/bosses |

## Project layout

```
autoloads/      SaveManager, RunState, RoomGenerator, Combat, UIManager, Controls, Sfx, Fx, PrioConfig
scripts/        Player, Enemy, Boss, Minion, Projectile, PoisonCloud, Room, Floor, HUD, Hub,
                UpgradeMenu, BearerSelect, BoonSelect, SpellSelect, PauseMenu, HelpMenu, Win, Lose, Minimap
scenes/         Main, Hub, Floor, Room, Player, Enemy, Boss and the test scenes
assets/         Generated pixel art (tools/gen_art.py)
tools/          gen_art.py, shots.gd, run_tests.sh, export_web.sh
tests/          Headless test scripts (scenes/*Test.tscn)
docs/           PLAYING.txt, README.md, screenshots
.github/        CI: headless tests; release workflow on v* tags
```

## Credits & license

- **Concept, direction, playtesting:** SirSobhan0
- **Design, code, generated art, synthesized audio, docs:** Hermes Agent (Nous Research)
- **Original "Necromancy Ring" idea** (persistent Ring floors, NG+ cycle reset) by SirSobhan0

MIT © 2026 SirSobhan0 and Hermes Agent (Nous Research) — see [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
