# Changelog

## v1.5.1 — "Only Your Buttons" (2026-12-17)

- **Born slots are now the actual skill buttons from turn one.** `skill_slot_count()` equals the mortal's born capacity; the HUD renders only that many buttons (Q, E, R, T, C, V in order) and moves Blink right after them. Keys for slots the mortal was not born with do nothing and are not shown. Empty born buttons show dimmed until filled.
- **The Ring can never add a button.** Ring levels only grant skill drafts while `skills.size() + pending_skill_picks < born_slots`; once every born button is full, drafts offer refinements only. `learn_skill` rejects any new skill beyond the born cap (a force-6 or two-button mortal can never hold more skills than buttons).
- **Starting spells are class-only.** Mutation extras are now drawn from an explicit `class_start_pool()` — tier-1 skills of the bearer's own school — and never from the Ring's school.
- HUD shows `Buttons n/m`; BearerSelect says "Skill buttons: N born"; help overlay and docs updated.
- Tests: RingTest updated for immediate born buttons + pick gating; GrandTest asserts 2-button mortal cannot learn a third skill and all starting skills match the class school. All 19 runs pass.

## v1.5.0 — "Born Limits" (2026-12-17)

### Mortal-born skill slots
- **Slots are now a mortal trait the Ring cannot raise.** Each bearer is born with a floor-scaled norm (1 slot on floors 1–19, 2 on 20–39, 3 on 40–59, 4 on 60–79, 5 on 80–99, 6 on floor 100), a class tendency (rogue/duelist/ranger/sorcerer/necromancer +1, berserker −1) and a **mutation roll**: 22% for +1 slot and +1 starting skill, 5% for +2 slots and +2 starting skills.
- Ring levels now open slots at 1/2/4/6/8/10/12/14, but `skill_slot_count()` is capped by the mortal's born capacity — the Ring cannot exceed it. Mutated mortals start with 2–3 skills and can reach 6 slots.
- **Six skill slots** supported end-to-end: new `spell_e`/`spell_f` actions (C/V, LT/RT), HUD shows six slots + blink with per-skill Lv badges, BearerSelect card shows born slots / mutation / starting skills / companions at the chosen floor.

### Skill levels
- Drafting a skill you already know now **refines it** instead of being a dead pick: Lv1 → Lv3, +30% power and −8% cooldown per level, +1 projectile per level on bolt skills. Drafts always include one available refinement; SpellSelect shows "REFINE Lv1 → Lv2" and an Upgrade button; HUD marks upgraded skills.
- Added 7 second-wave school spells (Grave Tide, Blood Pact, Iron Bulwark, Cinder Lance, Night Terrors, Hunter's Volley, Blessed Ground) — 58 skills total.

### Starting parties: depth-scaled, nameless, visually distinct
- Floor 1 begins **alone** unless the 18% companion roll fires; 1 companion from Floor 10, 2 from 25, 3 from 45, 4 from 70, plus one for the Necromancer (party cap 5, 6 with Death March).
- **Companions are fully procedural:** a random class (distinct within the party), 1–2 random tier-1 skills from that class's school (Minions periodically cast their skill as a coloured bolt), and a look chosen from **36 generated adventurer portraits** — no two party members share a look. Name labels now show the class only (no invented names).

### Enemy & boss variety
- **3 new enemies (15 total):** Censer Wraith (drops lingering poison clouds that tick damage), Bone Ballista (immobile sniper with a red telegraph ring and heavy bolt), Cinder Thrall (fast, erratic, pack fighter). New sprites and behaviours; poison cloud implemented in `scripts/PoisonCloud.gd`.
- **2 new bosses (7 styles total):** The Bone Tyrant (aimed bone fans, heavy charge, thrall servants, phase-2 ring bursts) and The Ashen Widow (skittering strafes, crossing fans, teleports, brood summons). Boss cycle is now `(floor-1) % 7`; new 48×48 sprites.

### QoL / polish
- HUD shows `Slots n/m`, per-skill levels, six ability slots, items/relics; skill cooldowns use the levelled cooldown.
- Help overlay rewritten for six skills, born slots/mutation, skill levels, relics/items, 15 enemies and 7 bosses.
- GrandTest extended: skill refinement/cap, born-slot norm/class/mutation matrix, Ring-can't-exceed-cap, party size by depth, distinct classes/looks/skills, censer clouds, ballista shots, both new bosses, 100-floor ladder with 7 boss styles.
- Test harness: `debug_open_slots` added so multi-skill tests can bypass the born cap deterministically; RingTest draft checks now accept refinement cards. All 19 runs pass.

## v1.4.0 — "The Hundred Floors" (2026-12-17)

### One hundred floors in five acts
- **The dungeon is now 100 floors** across five acts — The Shallows (1–20), The Ossuary (21–40), The Choir (41–60), The Abyss (61–80), The Endless Crypt (81–100). Mazes grow from 12 rooms (Floor 1) to 63 (Floor 100); floors 1–5 keep their original sizes. Beating Floor 100's boss starts the next cycle.
- **Bosses every five floors:** the five boss styles cycle across all 100 floors (`(floor-1) % 5`), scaling with depth. Enemy HP/damage now scale +10% per floor.
- **Acts in UI:** floor banner shows Act name; HUD shows `Floor N/100 · Act N`.
- **Ring extended:** Ring level cap raised from 10 to 30 (+5 HP, +1.5 attack, +3% skill power per level); boon drafts now at levels 3/5/8/12/16/20/24/28 so the 100-floor run keeps handing out boons.

### Starting parties & permanently raised dead
- **Every run starts with a party** (was Floor 2+ only): 1 companion on Floors 1–24, 2 on 25–49, 3 from 50; Necromancer gets +1 party cap and an extra member. Party cap 3 base (4 with Necromancer or Death March relic).
- **Grave Binding boon (epic):** kills have a 15% chance to raise the slain enemy into your **permanent party** (`Risen <name>`, 60% HP, 70% damage, untinted sprite of its kind). New allies spawn immediately via `RunState.party_changed` → Floor.
- **Ring spell school (5 new skills, drafted at Ring level 6+ for every bearer):**
  - **Bind the Dead** — converts your nearest risen minion into a permanent party member (45+ HP, full damage) in one cast.
  - **Harvest Souls, Ring Pulse, Death Gate, Soul Chains.**
- **Bound/raised allies** persist across floors (spawned at each floor start), are removed from the minion pool, fight and die like companions.

### Relics & items
- **16 unique relics** (no stacking): Ashen Heart, Grave Lens, Soul Anchor, Iron Ring, Blood Vial, Swift Iron, Bone Crown, Ring Attunement, Legion Seal, Echoing Ring, Hollow Heart, Death March, Cinder Ward, Soul Lantern, Ring of Ruin, Quiet Step. Drops: bosses always, elites 40%, treasure 20%, cursed chest 30%.
- **5 one-use items** (bag of 3, key **G** / gamepad R3): Health Flask, Soul Bomb, Bone Charm, Ring Shard, Grave Ward. HUD shows relic count and current items.
- New input action `use_item` bound to G and JOY_BUTTON_RIGHT_STICK.

### New classes, enemies & sprites
- **3 new bearers (12 total):** Necromancer (bone, larger party, +10% spell), Sorcerer (ember, +20% spell), Berserker (iron, +5 attack, slower swings).
- **12 class sprites** (`class_<id>.png`) generated with per-class palette and gear (shield, staff, bow, mace, dagger, axe, orb, skull). BearerSelect and the Player now use them.
- **3 new enemies (12 total):** Mirror Wraith (teleports near you, fires three-way volleys), Bone Summoner (keeps distance, summons husks), Iron Juggernaut (slow, high HP, ground slam within 95 range). New sprites.
- New spells/icons reused existing generated art.

### Animation & feedback
- **Class attack styles:** heavy (knight/barbarian/berserker — big slow arc + shake), quick (rogue/duelist/ranger — double arc), arcane (casters — arc + sparkle), plus school-coloured casts and expanding ring waves (`Fx.arc_slash`, `Fx.ring_wave`).
- **Enemy animation:** spawn pop-in, idle bob, red windup/fuse pulse, lunge on contact and ranged fire (with muzzle burst), boss slam flash; Minion/party idle bob.
- **Player/member bob and regen** (Soul Lantern).

### Tests & docs
- New `GrandTest`: all 100 floors generate connected mazes with one boss and valid omen/act; boss cycle covers 5 styles; floor-100 scaling; starting party scaling; 16 relics; 5 items and their use effects; Ring school gating + Bind the Dead → party; Grave Binding raise on kill; Mirror Wraith / Bone Summoner / Iron Juggernaut behaviour; class sprites; Floor 100 scene load. Suite is now 19 runs; README, Help overlay and docs updated.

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
