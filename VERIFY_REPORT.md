# Gravebound — Verification Report

Date: 2026-12-17
Project: `/home/sobhan0/Projects/gravebound`
Engine: Godot 4.7.2.stable.arch_linux.ed1daf0bf
Version: v1.1.0 "The Ring Remembers"

## Criterion lines

CRITERION test-suite: met — `tools/run_tests.sh` exits 0 with every scene green (`ALL TESTS PASSED`):
CombatTest, EconomyTest, SaveTest, ComplexityTest, RingTest, BearerTest, InventoryTest, PolishTest,
DungeonTest, RunTest, InputTest, FullRunTest floors 1–3.

CRITERION upgrade-caps: met — EconomyTest buys an upgrade to `UPGRADE_MAX` (5), confirms the 6th purchase is
refused with no essence change, cost rises by 25/level, menu row shows `Lv 5/5` and a disabled `MAX` button,
and levels persist across `load_game()`.

CRITERION roguelike-boosts: met — ComplexityTest confirms stacked boons (2× Twin Bolt = +2 bolts, 3rd refused),
unique epics, stack metadata, rarity-weighted 3-card rolls; BearerTest confirms all 4 bearers' stat modifiers
(HP/attack/damage-taken/move/spell/crit/attack-speed/blink), new boon modifiers (Bone Plating, Glass Cannon,
Corpse Tithe, Keen Eye, Arcane Echo) and the BearerSelect screen (4 cards).

CRITERION ring: met — RingTest confirms the Ring floor only moves deeper, persists across `load_game()`, is
clamped to 3, SpellSelect starts the run at the pending floor with the right number of extra boon picks,
cycle 2 scales enemy HP/damage ×1.25 and essence ×1.25, `complete_cycle()` advances the cycle, resets the Ring
to floor 1 and persists both; Floor banks souls with Grave Tithe (+20% → 120 from 100) and remembers the floor;
death records the death, banks souls, keeps the Ring on the floor reached and locks the floor.

CRITERION full-run: met — FullRunTest: `FULL_RUN_FLOOR_1_PASS path=11 rooms=12`,
`FULL_RUN_FLOOR_2_PASS path=12 rooms=15`, `FULL_RUN_FLOOR_3_PASS path=8 rooms=20`.

CRITERION inventory: met — InventoryTest prints `enemy_types=6 minion_types=2 meta_upgrades=8
upgrade_max_levels=40 bearers=4 bosses=3 floors=3 spell_slots=3 spell_variants=9 boons=19 capped_boons=19
spells_script=true`.

CRITERION web-export: met — `godot --headless --path . --export-release "Web" build/index.html` exits 0;
`build/` holds index.html, index.js, index.pck (1.29 MB), index.wasm (39.5 MB); `gravebound-web.zip` (11.5 MB)
rebuilt. Headless Chromium over CDP loaded the build and walked the new flow end-to-end: Hub → Start Run →
BearerSelect (picked The Knight) → SpellSelect (Scattershot / Blood Nova / Bone Host) → maze floor →
pause/resume → movement, blink, three spells on cooldown, attack; screenshots reviewed (no clipping).

CRITERION save-isolation: met — every test scene calls `SaveManager.begin_test_save()`, which redirects saves to
`user://gravebound_test_save.json`; the real `user://gravebound_save.json` was verified unchanged after the
full suite. Pre-v1.1 save residue was backed up to `gravebound_save.backup-before-v1.1.json` and the active save
reset to clean defaults with the new fields.

CRITERION screenshots: met — `tools/shots.gd` (Wayland session, real GPU renderer) captured 8 screens
(1280×720 after downscale) into `docs/screenshots/`: hub, upgrade_menu, bearer_select, spell_select,
boon_select, game_start, game_combat, pause_menu. Layout reviewed via vision checks: bearer card text wraps,
boon cards show rarity/stacks/reroll, upgrade footer no longer overlaps, minimap draws explored rooms,
adjacent room outlines, corridors and a player marker.

## Known limits

- No manual human playthrough was performed overnight; verification is scripted (headless tests, CDP-driven
  web playthrough, engine-rendered screenshots reviewed by vision checks).
- CI workflow (`.github/workflows/ci.yml`) is authored but has not run on GitHub yet (repo is local until pushed).
- Balance is tuned by reasoning and tests, not by long play sessions; numbers live in `autoloads/SaveManager.gd`
  (upgrade steps/caps, cycle scaling) and `autoloads/RunState.gd` (boons, bearers, spells).
