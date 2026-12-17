# Gravebound

A dark-fantasy rogue-lite action game built in Godot 4.7.2 (GDScript). You are not a hero — you are the cursed necromantic Ring, and every run begins when a random mortal picks you up.

## What it is

Gravebound is a top-down 2D roguelite with procedurally generated maze floors, a Ring that levels up during play, skill branches drafted from each bearer's starting skill, companions and raised minions, permanent meta-upgrades, boss rooms at the end of every floor, and New Game Plus cycles. The bearer starts as an ordinary human and is transformed into a lich the longer they wear the Ring.

## Features

- **The Ring chooses:** every run starts with a randomly drawn mortal from **9 classes** — Lich, Knight, Pyromancer, Rogue, Ranger, Cleric, Barbarian, Wretch, Duelist. No picking; the Ring decides and shows you who it found.
- **Mortal beginnings:** a bearer starts with exactly **one skill** — the starting skill of their school. They do not have four skills at once.
- **Ring leveling:** kills feed the Ring (10 XP each, 20 for elites). Levels grant +4 max HP, +1 attack and +2% skill damage. The Ring caps at level 10.
- **Human to lich:** the bearer's body changes at Ring levels 3, 5 and 7 — Mortal → Marked → Hollowed → Lich (new sprite, aura and palette).
- **Skill branches (7 schools, 46 skills):** Ring levels 2, 4 and 6 unlock skill slots (1 → 2 → 3 → 4). Each unlock offers three skills from the bearer's own school — the branch that grows out of their random starting skill. Bone (bolts, volleys, lances, bursts, four summon skills), Blood (drain, nova, rend, tide), Iron (bashes, slams, bulwark), Ember (ember bolt, cinder fan, firestorm), Shadow (dart, night volley, umbral rend, void lance), Hunt (arrow, triple shot, piercing arrow, hunter's mark), Holy (smite, radiance, judgment, sanctuary). Seven **apex skills** enter the pool at Ring level 6.
- **Ring boons:** Ring levels 3, 5 and 8 grant a free boon draft right in the dungeon. Boons also appear between floors. Each boon stacks to its own limit (common ×3, rare ×2, epic ×1); 26 boons including Grave Attunement (+25% Ring XP), Second Wind, Vampiric Rite, Blink Shock, Undying, Minion Lord and Haste.
- **Summons fixed:** raised minions now follow you when no enemy is in the room, only fight enemies in the active room, ride along when you change rooms, and obey the cap (2 base, raised by Legion). Four summon skills: Raise Dead, Bone Host, Raise Archer, Grave Colossus.
- **Parties:** deeper runs begin with companions (1 on Floor 2, 2 on Floors 3–5): Sera the Ash (Knight), Vell the Quick (Rogue), Brother Otho (Cleric), Mira Cinder (Pyromancer). They spawn with you, follow, fight, show names, and stay dead if they fall.
- **Floors:** 5 seeded mazes (Floor 1: 12 rooms, Floor 2: 15, Floor 3: 20, Floor 4: 24, Floor 5: 30). Each floor offers 2–3 room choices; the boss waits in the furthest room and only wakes when you enter.
- **Room types:** start, combat, elite, shrine (heal 35%), treasure (souls + HP, spikes), blood altar (18% max HP for a boon), library (free skill draft; your Ring Echo comes first), cursed chest (ambush), boss.
- **Floor Omens:** floors 2–5 roll Blood Moon, Iron Hide, Soul Tide, Silence, Frenzy or Grave Wind — a modifier for the whole floor.
- **Enemies:** 9 behaviours (melee, ranged, tank, charger, orbiter, reaver, exploding Bomber, healing Acolyte, dividing Splitter) with elite affixes (Frenzied, Warded, Volatile) and 5 bosses (Warden, Sovereign, Regent, Silent Choir, Grave Devourer).
- **Combat:** melee attack, blink teleport dash through enemies with i-frames, up to four skills, minion sacrifice for healing.
- **Meta-upgrades:** 8 permanent upgrade tracks at the Hub, 5 levels each (40 levels total), bought with banked essence — upgrades persist across runs.
- **Cycles (New Game Plus):** beat the final boss and the Ring falls back to Floor 1; enemies and bosses grow stronger per cycle, essence gains grow too.
- **Controller support:** full gamepad bindings (move, attack, blink, four skills, sacrifice, pause, drafts with D-pad + A).
- **Pause:** ESC / Start / pause button — Resume, Restart Floor, Abandon Run, Mute. M key or pause button mutes.
- **How to Play:** overlay in the Hub covering controls, dungeon rules, Ring levels and boons.

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | WASD | Left stick / D-pad |
| Melee attack | J | A |
| Blink teleport | Space | B |
| Skill 1–4 | Q / E / R / T | X / Y / RB / Back |
| Sacrifice minion | F | LB |
| Draft card | 1 / 2 / 3 | D-pad + A |
| Reroll draft | R | — |
| Pause | Esc | Start |
| Mute sound | M | — |

## Premise

You are the Ring — an ancient necromantic artifact lost in a dungeon. Mortals find you, wear you, die. The Ring chooses its bearer at random. A fresh mortal starts with one skill, and grows stronger as the Ring feeds on the dead. When the bearer dies, the Ring stays on that floor; the next run begins there with a new mortal. Each level pushes the wearer further from humanity, until the lich remains. Beat the fifth boss and the Ring is cast back to Floor 1: a new cycle begins, the dungeon grows deadlier, and your power compounds.

## Build & run

- **Godot:** 4.7.2 stable (Arch Linux headless build confirmed).
- **Run:** `godot --path .` or open the project folder in the Godot editor.
- **Tests:** `bash tools/run_tests.sh` — 16 test runs covering combat, economy, dungeon generation, save/load, Ring leveling, random bearers, skills, minions, party, omens, affixes, new rooms, caps, mute, help overlay and full runs of all 5 floors.
- **Web export:** `build/` contains an HTML5 export (WebGL2/compatibility renderer) — `index.html`, `index.js`, `index.wasm`, `index.pck`.

## Assets

All art and sounds were generated locally with `tools/gen_art.py` (deterministic pixel-art PNGs and WAV SFX) — no external asset downloads.

## Repository

Gravebound is a standalone Godot project under `/home/sobhan0/Projects/gravebound`, already a git repository with author credit in each commit. To publish:

```
git remote add origin <your-github-repo>
git push -u origin main
```

Design & code: Hermes Agent (Nous Research). Engine: Godot 4.

## Screenshots

`docs/screenshots/` — hub.png, upgrade_menu.png, bearer_select.png, spell_select.png, boon_select.png, game_start.png, game_combat.png, pause_menu.png. (These captures are from an earlier build and may show the older selection screens.)
