# Changelog

## v1.3.0 — "The Deepest Floors" (2026-12-17)

### Five floors, five bosses
- **The dungeon is now five floors** (was three): 12 / 15 / 20 / 24 / 30 rooms. Beating Floor 5's boss starts the next cycle.
- **Two new bosses with new AI:** The Silent Choir (Floor 4 — spirals, bullet rings on teleport, summons Choir Acolytes) and the Grave Devourer (Floor 5 — heavy charges, ring bursts, summons Cinder Bombers). New sprites `boss_choir.png`, `boss_devourer.png`.
- The Ring's resting floor, hub start floor and party size now extend to Floor 5 (1 companion from Floor 2, 2 from Floor 3).

### New enemies & elite affixes
- **Three new enemy behaviours:** Cinder Bomber (arms a fuse and explodes), Choir Acolyte (heals nearby enemies for 22% max HP every 2.8s), Grave Splitter (splits into two smaller husks on death). Roster is now 9 enemies with new generated sprites.
- **Elite affixes (Floor 2+):** Frenzied (+40% speed, +10% damage), Warded (35% damage reduction), Volatile (explodes on death with a ring of orbs). Elites and 35% of ordinary enemies can roll one.

### Floor Omens
- Every floor 2–5 rolls one of six **Omens** for the whole floor: Blood Moon (enemies +20% speed/damage), Iron Hide (+30% enemy HP), Soul Tide (+50% souls), Silence (+25% skill cooldowns), Frenzy (player cooldowns −15%, enemy damage +15%), Grave Wind (+50% Ring XP). Shown in the floor banner and HUD.

### New rooms
- **Blood Altar:** sacrifice 18% max HP for an immediate boon draft.
- **Library:** grants a free skill draft if a slot is open (otherwise 30 souls + 8 HP).
- **Cursed Chest:** 25 souls up front, then springs an ambush; doors stay locked until it is cleared.
- **Ring Echoes:** on death the Ring remembers the bearer's latest skill (`SaveManager.echo_skill`, persisted); a Library offers that skill first to the next bearer. Shown in the hub.

### Depth & build variety
- **Seven apex skills** (tier 2) unlock in drafts at Ring level 6: Army of the Dead, Crimson Cathedral, Titan's Fall, Pyre, Nightfall, Volley of Fangs, Rapture. 46 skills total.
- **Five new boons (26 total):** Vampiric Rite (skill lifesteal), Blink Shock (blink bursts), Undying (epic: survive a killing blow once per floor), Minion Lord (+30% minion damage / +20% HP), Haste (+8% move, faster attacks).
- Updated Help overlay with the new rules; `DeepTest` added (omens, new enemies, affixes, apex gating, new boons, altar/library/cursed rooms, echo, floor 4 load); FullRunTest now walks all five floors. All tests pass; README/CHANGELOG updated.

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
