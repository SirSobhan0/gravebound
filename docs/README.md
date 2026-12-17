# Gravebound

A dark-fantasy rogue-lite action game built in Godot 4.7.2 (GDScript). You are not a hero — you are the cursed necromantic Ring, and every run begins when a random mortal picks you up.

## What it is

Gravebound is a top-down 2D roguelite with a procedural **100-floor dungeon in five acts**, a Ring that levels up during play and grants its own necromantic spells, skill branches drafted from each bearer's starting skill, starting parties and permanently raised dead, relics and one-use items, permanent meta-upgrades, a boss every five floors, and New Game Plus cycles. The bearer starts as an ordinary human and is transformed into a lich the longer they wear the Ring.

## Features

- **The Ring chooses:** every run starts with a randomly drawn mortal from **12 classes**, each with its own sprite, palette, weapon and attack style — Lich, Knight, Pyromancer, Rogue, Ranger, Cleric, Barbarian, Wretch, Duelist, Necromancer, Sorcerer, Berserker. No picking; the Ring decides and shows you who it found.
- **Mortal beginnings:** a bearer starts with exactly **one skill** — the starting skill of their school — and a small starting party.
- **Starting parties:** every run begins with companions who fight and follow you. 1 companion on Floors 1–24, 2 on Floors 25–49, 3 from Floor 50; the Necromancer keeps one more (party cap 3 base). Companions persist between floors and stay dead if they fall.
- **Ring leveling (30 levels):** kills feed the Ring (10 XP each, 20 for elites). Each level grants +5 max HP, +1.5 attack and +3% skill damage. Skill slots open at levels 2, 4 and 6 (1 → 2 → 3 → 4); boon drafts at 3, 5, 8, 12, 16, 20, 24 and 28.
- **Human to lich:** the bearer's body changes at Ring levels 3, 5 and 7 — Mortal → Marked → Hollowed → Lich.
- **Skill branches (8 schools, 51 skills):** Bone, Blood, Iron, Ember, Shadow, Hunt, Holy — plus **Ring spells**, the Ring's own necromancy, which enter drafts at Ring level 6 for every bearer:
  - **Bind the Dead** — binds your nearest risen minion into your **permanent party**; it walks with you across floors.
  - **Harvest Souls** (drain nova), **Ring Pulse** (wide shockwave), **Death Gate** (heavy rend heal), **Soul Chains** (three piercing chains).
  - Seven **apex skills** unlock at Ring level 6 (Army of the Dead, Crimson Cathedral, Titan's Fall, Pyre, Nightfall, Volley of Fangs, Rapture).
- **Ring boons (27):** drafted at Ring levels 3/5/8/12/16/20/24/28 and between floors. Each stacks to its own limit (common ×3, rare ×2, epic ×1). Includes **Grave Binding** (epic — kills have a 15% chance to raise the slain into your permanent party), Grave Attunement, Second Wind, Vampiric Rite, Blink Shock, Undying, Minion Lord and Haste.
- **Relics (16):** unique run-long artifacts with no stacking, dropped by bosses (always), elites (40%), treasure chests (20%) and cursed chests (30%): Ashen Heart, Grave Lens, Soul Anchor, Iron Ring, Blood Vial, Swift Iron, Bone Crown, Ring Attunement, Legion Seal, Echoing Ring, Hollow Heart, Death March (+1 party cap), Cinder Ward (thorns), Soul Lantern (regeneration), Ring of Ruin, Quiet Step.
- **Items (5):** one-use consumables held in a bag of three, used with **G / R3** — Health Flask (40% heal), Soul Bomb (70 damage to the room), Bone Charm (two free minions), Ring Shard (80 Ring XP), Grave Ward (2.5 s invulnerability). Found in chests, cursed chests and boss kills.
- **100 floors, 5 acts:** The Shallows (1–20), The Ossuary (21–40), The Choir (41–60), The Abyss (61–80), The Endless Crypt (81–100). Mazes grow from 12 rooms on Floor 1 to 63 on Floor 100; every floor offers 2–3 room choices. Enemy health and damage scale +10% per floor.
- **Bosses every five floors:** five boss styles with distinct AI — Warden, Sovereign, Regent, Silent Choir, Grave Devourer — cycling across all 100 floors, each scaling with depth and dropping a relic and an item.
- **Floor Omens:** floors 2+ roll one of six floor-wide modifiers — Blood Moon, Iron Hide, Soul Tide, Silence, Frenzy or Grave Wind.
- **Room types:** start, combat, elite, shrine (heal 35%), treasure (souls + HP + item), blood altar (18% max HP for a boon), library (free skill draft; your Ring Echo comes first), cursed chest (item + ambush), boss.
- **Enemies (12):** melee, ranged, tank, charger, orbiter, reaver, exploding **Cinder Bomber**, healing **Choir Acolyte**, dividing **Grave Splitter**, teleporting **Mirror Wraith** (three-way volleys), **Bone Summoner** (calls husks), **Iron Juggernaut** (ground slam). Elites roll Frenzied, Warded or Volatile affixes.
- **Animation & feedback:** class-specific sprite, walk bob, attack arcs (heavy / quick / arcane styles per class), school-coloured cast rings, rolling blink; enemies pop in on spawn, bob while idle, flash while winding up or fusing, lunge on attacks and fire muzzle bursts; bosses pulse by phase.
- **Combat:** melee attack, blink teleport dash through enemies with i-frames, up to four skills, minion sacrifice for healing, raised dead capped at 2 (+Legion).
- **Meta-upgrades:** 8 permanent upgrade tracks at the Hub, 5 levels each (40 levels total), bought with banked essence — upgrades persist across runs.
- **Cycles (New Game Plus):** beat Floor 100 and the Ring falls back to Floor 1; enemies and bosses grow stronger per cycle, essence gains grow too.
- **Controller support:** full gamepad bindings (move, attack, blink, four skills, sacrifice, use item, pause, drafts with D-pad + A).
- **Pause:** ESC / Start — Resume, Restart Floor, Abandon Run, Mute. M mutes.
- **How to Play:** overlay in the Hub covering controls, dungeon rules, Ring levels, Ring spells, relics and items.

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | WASD | Left stick / D-pad |
| Melee attack | J | A |
| Blink teleport | Space | B |
| Skill 1–4 | Q / E / R / T | X / Y / RB / Back |
| Sacrifice minion | F | LB |
| Use item | G | R3 |
| Draft card | 1 / 2 / 3 | D-pad + A |
| Reroll draft | R | — |
| Pause | Esc | Start |
| Mute sound | M | — |

## Premise

You are the Ring — an ancient necromantic artifact lost in a dungeon. Mortals find you, wear you, die. The Ring chooses its bearer at random. A fresh mortal starts with one skill and a handful of companions, and grows stronger as the Ring feeds on the dead. When the bearer dies, the Ring stays on that floor; the next run begins there with a new mortal. Each level pushes the wearer further from humanity, until the lich remains. Beat the boss of Floor 100 and the Ring is cast back to Floor 1: a new cycle begins, the dungeon grows deadlier, and your power compounds.

## Build & run

- **Godot:** 4.7.2 stable (Arch Linux headless build confirmed).
- **Run:** `godot --path .` or open the project folder in the Godot editor.
- **Tests:** `bash tools/run_tests.sh` — 19 test runs covering combat, economy, dungeon generation, save/load, Ring leveling, random bearers, skills, minions, party, omens, affixes, new rooms, caps, mute, help overlay, all five early floors, the 100-floor ladder, relics, items, Ring spells and class sprites.
- **Web export:** `build/` contains an HTML5 export (WebGL2/compatibility renderer) — `index.html`, `index.js`, `index.wasm`, `index.pck`.

## Assets

All art and sounds were generated locally with `tools/gen_art.py` (deterministic pixel-art PNGs and WAV SFX) — 128 files, no external asset downloads.

## Repository

Gravebound is a standalone Godot project under `/home/sobhan0/Projects/gravebound`, already a git repository with author credit in each commit. To publish:

```
git remote add origin <your-github-repo>
git push -u origin main
```

Design & code: Hermes Agent (Nous Research). Engine: Godot 4.

## Screenshots

`docs/screenshots/` — hub.png, upgrade_menu.png, bearer_select.png, spell_select.png, boon_select.png, game_start.png, game_combat.png, pause_menu.png. (These captures are from an earlier build and may show the older selection screens.)
