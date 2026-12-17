# Changelog

## v1.2.0 — "The Ring Wears Mortals" (2026-12-17)

### Random mortals & the Ring's wear
- **The bearer is random.** Hub "Start Run" draws a class at random from **9 bearers** — Lich, Knight,
  Pyromancer, Rogue, Ranger, Cleric, Barbarian, Wretch and Duelist. The old 4-card picker is now a single
  reveal card ("The Ring Chooses") showing the mortal, their school and their starting skill.
- **Hub subtitle removed** ("A lich breaks out of the underworld").
- **Mortals start human and become liches.** A new `human.png` sprite is used until Ring level 7; levels 3,
  5 and 7 change the form palette/aura and at 7 the bearer takes the lich sprite (forms: Mortal → Marked →
  Hollowed → Lich). The HUD shows the current form.
- **Mortals start with one skill**, not four.

### Ring leveling, skill branches & boons
- **Ring leveling implemented end-to-end.** Kills grant 10 Ring XP (20 for elites). Each of the 10 levels
  grants +4 max HP, +1 attack and +2% skill power.
- **Skill slots unlock with the Ring:** slot 2 at level 2, slot 3 at level 4, slot 4 at level 6. A slot
  unlock queues a skill draft overlay (`SpellSelect`) offering three skills from the bearer's own school.
- **7 schools / 39 skills**, branched from the random starting skill: Bone (9 incl. 4 summons), Blood (5),
  Iron (5), Ember (5), Shadow (5), Hunt (5), Holy (5). New skill effects are data-driven (bolt / nova / rend /
  summon) in `RunState.SKILLS` and cast by `Player.cast_skill`.
- **Boon drafts at Ring levels 3, 5 and 8** (`BoonSelect` overlay in the dungeon) in addition to the
  between-floor draft. Two new boons: Grave Attunement (+25% Ring XP) and Second Wind (heal on level-up);
  21 boons total.
- Fourth skill bound to `T` (keyboard) and `Back` (gamepad); HUD shows up to 4 skill slots + blink, a Ring
  level/XP bar and the form name.

### Summons & parties fixed
- **Summons now follow the player** when no enemy is in the room, **only target enemies in the active room**
  (`is_visible_in_tree`), and **reposition with the player on room transitions** instead of being left behind.
- **Starting parties:** runs beginning on Floor 2 bring one companion, Floor 3 brings two, drawn from Sera
  the Ash (Knight), Vell the Quick (Rogue), Brother Otho (Cleric), Mira Cinder (Pyromancer). They spawn with
  the player, follow, fight with name labels, and are recorded dead in `RunState.party` when they fall.
- `Minion.gd` gained `configure_party`, follow-leader movement, name labels and a leader reference.

### Tests & docs
- Rewrote `BearerTest`, `RingTest`, `ComplexityTest`, `VariantsTest` for the new systems; added party and
  Ring leveling checks; `InventoryTest` reports 9 bearers / 7 schools / 39 skills / 21 boons.
- All 12 test scenes pass; web build re-exported; README/CHANGELOG updated.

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
