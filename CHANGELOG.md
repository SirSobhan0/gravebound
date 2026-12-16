# Changelog

## v1.1.0 — "The Ring Remembers" (2026-12-17)

### Upgrade limits & roguelike progression
- **Meta-upgrades are now capped at 5 levels each** (`SaveManager.UPGRADE_MAX`). Costs rise by 25 essence per
  level owned. The upgrade menu shows `Lv x/5`, `MAX` on finished tracks, and disables capped rows.
- **Boons now have rarity and stack limits.** 19 boons total (was 10): 9 new ones — Bone Plating, Blood Pact,
  Keen Eye, Blink Reaver, Corpse Tithe, Quickened Hex, Glass Cannon (epic), Arcane Echo (epic) and Grave Tithe.
  Common boons stack to 3, rares to 2, epics are unique.
- **Rarity-weighted boon draft** (common 60 / rare 30 / epic 10) with rarity-coloured cards, stack counters and
  a **reroll for 15 souls** (`R`).
- **Four playable bearers (classes)** chosen at run start: The Lich (balanced), The Knight (bulwark),
  The Pyromancer (spellcaster), The Rogue (skirmisher). Each reshapes HP, attack, speed, crit, damage taken
  and spell power for the whole run.
- Seven new run modifiers wired through the bearer/boon systems: spell power, damage dealt/taken, crit bonus,
  attack speed, blink damage, kill-heal and arcane echo.

### The Necromancy Ring (mixed in from the "Necromancy Ring" idea)
- **The Ring remembers the floor.** When the bearer dies (or abandons), the Ring stays on that floor. The
  next run can begin from the deepest floor reached (with a button to start from Floor 1 instead). Skipped
  floors grant extra boon picks at the start of the run.
- **New Game+ cycles.** Beating the final boss casts the Ring back to Floor 1 and starts the next cycle:
  enemy and boss HP/damage +25% per cycle, essence banked +25% per cycle, with cycle shown on the HUD,
  hub, and end screens.
- **Grave Tithe** boon banks extra essence at the end of each floor.

### Quality of life & fixes
- Tests run against an isolated save file (`begin_test_save()`) and no longer touch the player's real save.
- Minimap now shows explored rooms, dim outlines of adjacent rooms, corridors and a player marker.
- Text wrapping fixed on bearer, boon and spell cards; upgrade menu footer no longer overlaps.
- Hub shows cycle, Ring floor and credits; BearerSelect screen added to the run flow
  (Hub → Bearer → Spells → Boons → Floor).
- New tests: `RingTest`, `BearerTest`; updated `EconomyTest`, `ComplexityTest`, `InventoryTest`;
  `tools/run_tests.sh` runs the whole suite.

## v1.0.0 (2026-12-16)

- Initial playable release: 3 maze floors (12/15/20 rooms), 2 bosses + third floor boss, 6 enemy behaviours
  with elite variants, 3 spell slots × 3 variants, 10 boons, 8 meta-upgrades, minions with sacrifice,
  blink teleport dash with i-frames, pause menu, controller support, web export.
