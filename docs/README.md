# Gravebound

A dark-fantasy rogue-lite action game built in Godot 4.7.2 (GDScript), where you wield a cursed necromantic ring as a lich through maze-like dungeon floors.

## What it is

Gravebound is a top-down 2D roguelite with procedurally generated floors, per-run spell drafts, permanent meta-upgrades, blink teleport dash, minions, elites, boss rooms at the end of each floor, and New Game Plus cycles.

## Features

- **Floors:** 3 seeded mazes (Floor 1: 12 rooms, Floor 2: 15 rooms, Floor 3: 20 rooms). Each floor offers 2–3 room choices between fights; the boss waits in the furthest room and only wakes when you enter.
- **Room types:** start, combat, elite, shrine (heal 35%), treasure (souls + HP, spikes), boss. All doors stay locked until the room is cleared.
- **Bearers:** Lich (balanced), Knight (+HP / +attack / damage reduction), Pyromancer (+30% spell power), Rogue (fast, crits).
- **Combat:** melee attack, blink teleport dash through enemies with i-frames, three spell slots (Bolt / Drain / Summon), minion sacrifice for healing.
- **Spell variants:** every spell has four drafted variants with different damage, cooldowns and effects — e.g. Grave Volley (5 shards), Soul Rend (heavy hit on nearest foe, lifesteal), Grave Colossus (huge tanky minion), Blood Nova (blast that heals for damage dealt).
- **Minions:** raise up to 2 minions at a time (default cap; boons raise it to 3). Sacrifice minions to heal.
- **Boons:** drafted between floors; stack up to limits (common ×3, rare ×2, epic ×1).
- **Meta-upgrades:** 8 permanent upgrade tracks at the Hub, 5 levels each (40 levels total), bought with banked essence — upgrades persist across runs.
- **Souls & essence:** banked at floor clear; the hub retains everything between runs.
- **Cycles (New Game Plus):** beat the final boss and the Ring falls back to Floor 1; enemies and bosses grow stronger per cycle, essence gains grow too.
- **Controller support:** full gamepad bindings (move, attack, blink, spells, sacrifice, pause, draft with D-pad + A).
- **Pause:** ESC / Start / pause button — Resume, Restart Floor, Abandon Run, Mute.
- **Mute:** M key or pause-menu button.
- **How to Play:** overlay in the Hub covering controls, dungeon rules and cycles.

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | WASD | Left stick |
| Melee attack | J | A |
| Blink teleport | Space | B |
| Spell 1 (Bolt) | Q | X |
| Spell 2 (Drain) | E | Y |
| Spell 3 (Summon) | R | RB |
| Sacrifice minion | F | LB |
| Draft card | 1 / 2 / 3 | D-pad + A |
| Reroll draft | R | — |
| Pause | Esc | Start |
| Mute sound | M | — |

## Premise

You are the Ring — an ancient necromantic artifact lost in a dungeon. Mortals find you, wear you, die. When a bearer dies, the Ring stays on that floor; the next run begins there with a new mortal strong enough to reach that depth. Beat the final boss on Floor 3 and the Ring is cast back to Floor 1: a new cycle begins, the dungeon grows deadlier, and your power compounds.

## Build & run

- **Godot:** 4.7.2 stable (Arch Linux headless build confirmed).
- **Run:** `godot --path .` or open the project folder in the Godot editor (press F6 on `integration_test_scene.tscn` for headless test scenes).
- **Tests:** `bash tools/run_tests.sh` — runs 11 test scenes covering combat, economy, dungeon generation, save/load, spells, minions, caps, mute, help overlay and full 3-floor runs.
- **Web export:** `build/` contains an HTML5 export (WebGL2/compatibility renderer) — `index.html`, `index.js`, `index.wasm`, `index.pck`.

## Assets

All art and sounds were generated locally with `tools/gen_art.py` (deterministic pixel-art PNGs and WAV SFX) — no external asset downloads, no disk filling.

## Repository

This is a proper standalone Godot project under `/home/sobhan0/Projects/gravebound`. Initialize git, add a remote on GitHub, and push:

```
git init
git add .
git commit -m "Gravebound v1.0 — necromantic ring roguelite"
git remote add origin <your-github-repo>
git branch -M main
git push -u origin main
```

Design & code: Hermes Agent (Nous Research). Engine: Godot 4.

## Screenshots

`docs/screenshots/` — hub.png, upgrade_menu.png, bearer_select.png, spell_select.png, boon_select.png, game_start.png, game_combat.png, pause_menu.png.
