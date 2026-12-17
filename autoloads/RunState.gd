extends Node

# Run-scoped state: the mortal bearer (class), the Ring's leveling, learned
# skills, boons (rarity + stack limits), the party roster and every derived
# modifier. Reset at the start of each run.

signal ring_leveled(level: int)
signal skills_changed
signal boons_changed
signal party_changed

const RARITY_WEIGHTS := {"common": 60, "rare": 30, "epic": 10}
const RARITY_COLORS := {
	"common": Color(0.72, 0.70, 0.92),
	"rare": Color(0.55, 0.85, 1.0),
	"epic": Color(1.0, 0.80, 0.42),
}

# --- The Ring -----------------------------------------------------------------

const RING_MAX_LEVEL := 30
const RING_XP_PER_KILL := 10
const RING_XP_BASE := 20
const RING_XP_STEP := 18
const SKILL_SLOTS_BY_LEVEL := [1, 2, 4, 6, 8, 10, 12, 14]   # ring level -> slot thresholds
const BOON_PICK_LEVELS := [3, 5, 8, 12, 16, 20, 24, 28]  # ring level -> free boon draft
const RING_HP_PER_LEVEL := 5.0
const RING_ATTACK_PER_LEVEL := 1.5
const RING_SPELL_PER_LEVEL := 0.03
const MAX_SKILL_SLOTS := 6
const PARTY_BASE_MAX := 5
const SKILL_MAX_LEVEL := 3

# --- Boons --------------------------------------------------------------------

const BOONS := {
	"bone_splinter": {"name": "Bone Splinter", "desc": "+25% melee damage per stack.", "rarity": "common", "max": 3},
	"grave_hunger": {"name": "Grave Hunger", "desc": "Steal 12% of melee damage as health per stack.", "rarity": "rare", "max": 2},
	"swift_shroud": {"name": "Swift Shroud", "desc": "+12% movement speed per stack.", "rarity": "common", "max": 3},
	"twin_bolt": {"name": "Twin Bolt", "desc": "Your bolt-type skills fire one extra shard per stack.", "rarity": "rare", "max": 2},
	"legion": {"name": "Legion", "desc": "+1 maximum raised minion per stack.", "rarity": "rare", "max": 2},
	"soul_feast": {"name": "Soul Feast", "desc": "+25% souls from kills per stack.", "rarity": "common", "max": 3},
	"ember_ward": {"name": "Ember Ward", "desc": "Enemies that touch you take 8 damage per stack.", "rarity": "common", "max": 3},
	"vitality": {"name": "Vitality", "desc": "+20 maximum health per stack.", "rarity": "common", "max": 3},
	"runic_mastery": {"name": "Runic Mastery", "desc": "-10% skill cooldowns per stack.", "rarity": "rare", "max": 2},
	"deaths_momentum": {"name": "Death's Momentum", "desc": "-15% blink cooldown per stack.", "rarity": "common", "max": 3},
	"bone_plating": {"name": "Bone Plating", "desc": "-7% damage taken per stack.", "rarity": "common", "max": 3},
	"blood_pact": {"name": "Blood Pact", "desc": "+20% skill damage per stack.", "rarity": "rare", "max": 2},
	"keen_eye": {"name": "Keen Eye", "desc": "+6% critical strike chance per stack.", "rarity": "common", "max": 3},
	"blink_reaver": {"name": "Blink Reaver", "desc": "+50% blink damage per stack.", "rarity": "rare", "max": 2},
	"corpse_tithe": {"name": "Corpse Tithe", "desc": "Every kill restores 3 health per stack.", "rarity": "rare", "max": 2},
	"quickened_hex": {"name": "Quickened Hex", "desc": "-12% melee cooldown per stack.", "rarity": "rare", "max": 2},
	"glass_cannon": {"name": "Glass Cannon", "desc": "+40% damage dealt, but +20% damage taken.", "rarity": "epic", "max": 1},
	"arcane_echo": {"name": "Arcane Echo", "desc": "20% chance a skill cast ignores its cooldown.", "rarity": "epic", "max": 1},
	"grave_tithe": {"name": "Grave Tithe", "desc": "+20% essence banked at the end of a floor per stack.", "rarity": "common", "max": 3},
	"grave_attunement": {"name": "Grave Attunement", "desc": "+25% Ring experience per stack.", "rarity": "common", "max": 3},
	"second_wind": {"name": "Second Wind", "desc": "Heal 18 when the Ring reaches a new level per stack.", "rarity": "rare", "max": 2},
	"vampiric_rite": {"name": "Vampiric Rite", "desc": "Skill damage heals 4% of damage dealt per stack.", "rarity": "rare", "max": 2},
	"blink_shock": {"name": "Blink Shock", "desc": "Blinking releases a 25-damage burst per stack.", "rarity": "rare", "max": 2},
	"undying": {"name": "Undying", "desc": "Once per floor, survive a killing blow with 1 HP.", "rarity": "epic", "max": 1},
	"minion_lord": {"name": "Minion Lord", "desc": "Raised minions deal +30% damage and have +20% HP per stack.", "rarity": "rare", "max": 2},
	"haste": {"name": "Haste", "desc": "+8% move speed and faster attacks per stack.", "rarity": "common", "max": 3},
	"grave_binding": {"name": "Grave Binding", "desc": "Kills have a 15% chance to raise the dead into your permanent party.", "rarity": "epic", "max": 1},
}

# --- Bearers (mortals the Ring wears) -----------------------------------------
# Every bearer starts with one skill from their school; more slots are unlocked
# by leveling the Ring. `school` decides which branches can be learned.

const BEARERS := {
	"lich": {
		"name": "The Lich", "title": "Gravebound", "school": "bone", "start_skill": "bone_bolt",
		"desc": "Neither living nor dead. Balanced in all things.",
		"hp": 0.0, "attack": 0.0, "move": 1.0, "spell": 1.0,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 1.0,
	},
	"knight": {
		"name": "The Knight", "title": "Oathbroken", "school": "iron", "start_skill": "shield_bash",
		"desc": "+30 max HP and +4 attack. Takes 15% less damage, moves 8% slower.",
		"hp": 30.0, "attack": 4.0, "move": 0.92, "spell": 1.0,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 0.85,
	},
	"pyromancer": {
		"name": "The Pyromancer", "title": "Cinderblessed", "school": "ember", "start_skill": "ember_bolt",
		"desc": "+30% skill damage and -2 attack. Frail: -15 max HP.",
		"hp": -15.0, "attack": -2.0, "move": 1.0, "spell": 1.3,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 1.0,
	},
	"rogue": {
		"name": "The Rogue", "title": "Gravewalker", "school": "shadow", "start_skill": "shadow_dart",
		"desc": "-15 max HP. +15% move speed, +12% attack speed, +8% crit, +20% blink damage.",
		"hp": -15.0, "attack": 0.0, "move": 1.15, "spell": 1.0,
		"attack_cd": 0.88, "crit": 0.08, "blink": 1.2, "damage_taken": 1.0,
	},
	"ranger": {
		"name": "The Ranger", "title": "Farsighted", "school": "hunt", "start_skill": "arrow_shot",
		"desc": "-10 max HP. +8% move speed, +10% attack speed, faster arrows.",
		"hp": -10.0, "attack": 0.0, "move": 1.08, "spell": 1.0,
		"attack_cd": 0.9, "crit": 0.04, "blink": 1.0, "damage_taken": 1.0,
	},
	"cleric": {
		"name": "The Cleric", "title": "Ash-Sworn", "school": "holy", "start_skill": "smite",
		"desc": "+10 max HP, +10% skill power, -2 attack. Steadies the party.",
		"hp": 10.0, "attack": -2.0, "move": 1.0, "spell": 1.1,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 0.95,
	},
	"barbarian": {
		"name": "The Barbarian", "title": "Blood-Marked", "school": "iron", "start_skill": "ground_slam",
		"desc": "+40 max HP, +6 attack, 10% slower, 10% slower swings.",
		"hp": 40.0, "attack": 6.0, "move": 0.9, "spell": 1.0,
		"attack_cd": 1.1, "crit": 0.0, "blink": 1.0, "damage_taken": 0.95,
	},
	"wretch": {
		"name": "The Wretch", "title": "Ring-Thief", "school": "blood", "start_skill": "life_drain",
		"desc": "-20 max HP, -4 attack. +15% skill power and steals life freely.",
		"hp": -20.0, "attack": -4.0, "move": 1.0, "spell": 1.15,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 1.0,
	},
	"duelist": {
		"name": "The Duelist", "title": "Quickblade", "school": "shadow", "start_skill": "umbral_rend",
		"desc": "-10 max HP. +10% move speed, +10% crit, fast strikes.",
		"hp": -10.0, "attack": 2.0, "move": 1.1, "spell": 1.0,
		"attack_cd": 0.85, "crit": 0.1, "blink": 1.1, "damage_taken": 1.0, "slots": 1,
	},
	"necromancer": {
		"name": "The Necromancer", "title": "Bone-Weaver", "school": "bone", "start_skill": "raise_skeleton",
		"desc": "+10 max HP, +10% skill power, one extra skill slot. Begins with a risen servant and a larger party.",
		"hp": 10.0, "attack": -2.0, "move": 1.0, "spell": 1.1,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 1.0, "party": 1, "slots": 1,
	},
	"sorcerer": {
		"name": "The Sorcerer", "title": "Starbound", "school": "ember", "start_skill": "firestorm",
		"desc": "+20% skill power, +20 max HP, one extra skill slot, -10% move speed.",
		"hp": 20.0, "attack": -2.0, "move": 0.9, "spell": 1.2,
		"attack_cd": 1.0, "crit": 0.02, "blink": 1.0, "damage_taken": 0.98, "slots": 1,
	},
	"berserker": {
		"name": "The Berserker", "title": "Red-Handed", "school": "iron", "start_skill": "war_hammer",
		"desc": "+20 max HP, +5 attack, +6% crit, swings 15% slower. One fewer skill slot.",
		"hp": 20.0, "attack": 5.0, "move": 1.02, "spell": 1.0,
		"attack_cd": 1.15, "crit": 0.06, "blink": 1.0, "damage_taken": 0.93, "slots": -1,
	},
}

const BEARER_ORDER := ["lich", "knight", "pyromancer", "rogue", "ranger", "cleric", "barbarian", "wretch", "duelist", "necromancer", "sorcerer", "berserker"]

# --- Skills -------------------------------------------------------------------
# `effect` decides how Player casts it:
#   bolt   -> count shards, spread (radians), mult, speed, pierce
#   nova   -> radius, mult, heal, leech
#   rend   -> range, mult, heal
#   summon -> kind, count, hp, dmg, speed

const SCHOOL_NAMES := {
	"bone": "Bone",
	"blood": "Blood",
	"iron": "Iron",
	"ember": "Ember",
	"shadow": "Shadow",
	"hunt": "Hunt",
	"holy": "Holy",
	"ring": "Ring",
}

const SKILLS := {
	# --- bone ---
	"bone_bolt": {"name": "Bone Bolt", "school": "bone", "effect": "bolt", "mult": 1.25, "count": 1, "cd": 1.5, "icon": "res://assets/icon_bolt.png", "desc": "A shard of bone. 125% damage."},
	"scattershot": {"name": "Scattershot", "school": "bone", "effect": "bolt", "mult": 0.85, "count": 3, "spread": 0.2, "cd": 2.2, "icon": "res://assets/icon_scattershot.png", "desc": "Three shards in a spread."},
	"bone_lance": {"name": "Bone Lance", "school": "bone", "effect": "bolt", "mult": 2.2, "count": 1, "speed": 900.0, "pierce": true, "cd": 3.0, "icon": "res://assets/icon_lance.png", "desc": "Fast lance that pierces, 220%."},
	"grave_volley": {"name": "Grave Volley", "school": "bone", "effect": "bolt", "mult": 0.6, "count": 5, "spread": 0.34, "cd": 2.8, "icon": "res://assets/icon_volley.png", "desc": "Five shards in a wide fan."},
	"marrow_burst": {"name": "Marrow Burst", "school": "bone", "effect": "nova", "mult": 1.4, "radius": 150.0, "cd": 6.0, "icon": "res://assets/icon_nova.png", "desc": "Bone shrapnel around you, 140%."},
	"raise_skeleton": {"name": "Raise Dead", "school": "bone", "effect": "summon", "kind": "Skeleton", "count": 1, "cd": 10.0, "icon": "res://assets/icon_raise.png", "desc": "Raise one random minion."},
	"bone_host": {"name": "Bone Host", "school": "bone", "effect": "summon", "kind": "mixed", "count": 2, "cd": 14.0, "icon": "res://assets/icon_host.png", "desc": "Raise two minions at once."},
	"bone_archer": {"name": "Raise Archer", "school": "bone", "effect": "summon", "kind": "Bone Archer", "count": 1, "cd": 8.0, "icon": "res://assets/icon_archer.png", "desc": "Raise a Bone Archer."},
	"bone_colossus": {"name": "Grave Colossus", "school": "bone", "effect": "summon", "kind": "Bone Colossus", "count": 1, "cd": 12.0, "icon": "res://assets/icon_colossus.png", "desc": "Raise a hulking Colossus: 130 HP, 22 damage."},
	# --- blood ---
	"life_drain": {"name": "Life Drain", "school": "blood", "effect": "nova", "mult": 0.9, "radius": 140.0, "heal": 14.0, "cd": 5.0, "icon": "res://assets/icon_drain.png", "desc": "Drain nearby enemies and heal 14."},
	"blood_nova": {"name": "Blood Nova", "school": "blood", "effect": "nova", "mult": 1.3, "radius": 200.0, "leech": 0.25, "cd": 7.0, "icon": "res://assets/icon_nova.png", "desc": "Large blast, heals 25% of damage dealt."},
	"crimson_siphon": {"name": "Crimson Siphon", "school": "blood", "effect": "nova", "mult": 1.0, "radius": 160.0, "heal": 10.0, "leech": 0.2, "cd": 6.0, "icon": "res://assets/icon_siphon.png", "desc": "Drain and heal 10 + 20% of damage."},
	"soul_rend": {"name": "Soul Rend", "school": "blood", "effect": "rend", "mult": 2.6, "range": 230.0, "heal": 0.18, "cd": 6.5, "icon": "res://assets/icon_rend.png", "desc": "Rips the nearest foe for 260%, healing 18%."},
	"blood_tide": {"name": "Blood Tide", "school": "blood", "effect": "nova", "mult": 0.85, "radius": 240.0, "leech": 0.35, "cd": 8.0, "icon": "res://assets/icon_nova.png", "desc": "Huge tide, heals 35% of damage dealt."},
	# --- iron ---
	"shield_bash": {"name": "Shield Bash", "school": "iron", "effect": "nova", "mult": 1.6, "radius": 120.0, "cd": 5.0, "icon": "res://assets/icon_nova.png", "desc": "A short, brutal bash, 160%."},
	"ground_slam": {"name": "Ground Slam", "school": "iron", "effect": "nova", "mult": 1.35, "radius": 200.0, "cd": 8.0, "icon": "res://assets/icon_nova.png", "desc": "Shatter the floor around you, 135%."},
	"iron_lance": {"name": "Iron Lance", "school": "iron", "effect": "bolt", "mult": 2.4, "count": 1, "speed": 820.0, "pierce": true, "cd": 4.0, "icon": "res://assets/icon_lance.png", "desc": "A hurled lance that pierces, 240%."},
	"war_hammer": {"name": "War Hammer", "school": "iron", "effect": "nova", "mult": 2.1, "radius": 150.0, "cd": 7.0, "icon": "res://assets/icon_nova.png", "desc": "Heavy hammer blow, 210%."},
	"bulwark": {"name": "Bulwark", "school": "iron", "effect": "nova", "mult": 0.8, "radius": 130.0, "heal": 18.0, "cd": 9.0, "icon": "res://assets/icon_drain.png", "desc": "Brace: 80% damage around you, heal 18."},
	# --- ember ---
	"ember_bolt": {"name": "Ember Bolt", "school": "ember", "effect": "bolt", "mult": 1.3, "count": 1, "cd": 1.6, "icon": "res://assets/icon_bolt.png", "desc": "A mote of lichfire, 130%."},
	"cinder_fan": {"name": "Cinder Fan", "school": "ember", "effect": "bolt", "mult": 0.85, "count": 3, "spread": 0.24, "cd": 2.4, "icon": "res://assets/icon_scattershot.png", "desc": "Three fans of fire."},
	"flame_lance": {"name": "Flame Lance", "school": "ember", "effect": "bolt", "mult": 2.3, "count": 1, "speed": 880.0, "pierce": true, "cd": 3.4, "icon": "res://assets/icon_lance.png", "desc": "Piercing spear of flame, 230%."},
	"firestorm": {"name": "Firestorm", "school": "ember", "effect": "nova", "mult": 1.5, "radius": 220.0, "cd": 8.0, "icon": "res://assets/icon_nova.png", "desc": "A ring of fire, 150%."},
	"ember_nova": {"name": "Ember Nova", "school": "ember", "effect": "nova", "mult": 1.25, "radius": 170.0, "leech": 0.12, "cd": 6.0, "icon": "res://assets/icon_siphon.png", "desc": "Burn nearby foes, heal 12% of damage."},
	# --- shadow ---
	"shadow_dart": {"name": "Shadow Dart", "school": "shadow", "effect": "bolt", "mult": 1.4, "count": 1, "cd": 1.4, "icon": "res://assets/icon_bolt.png", "desc": "A dart of night, 140%."},
	"night_volley": {"name": "Night Volley", "school": "shadow", "effect": "bolt", "mult": 0.8, "count": 3, "spread": 0.2, "cd": 2.2, "icon": "res://assets/icon_scattershot.png", "desc": "Three shadow shards."},
	"umbral_rend": {"name": "Umbral Rend", "school": "shadow", "effect": "rend", "mult": 2.7, "range": 240.0, "heal": 0.1, "cd": 6.0, "icon": "res://assets/icon_rend.png", "desc": "Tears the nearest foe, 270%."},
	"shade_burst": {"name": "Shade Burst", "school": "shadow", "effect": "nova", "mult": 1.35, "radius": 175.0, "cd": 6.5, "icon": "res://assets/icon_nova.png", "desc": "Shadows detonate around you, 135%."},
	"void_lance": {"name": "Void Lance", "school": "shadow", "effect": "bolt", "mult": 2.5, "count": 1, "speed": 950.0, "pierce": true, "cd": 4.0, "icon": "res://assets/icon_lance.png", "desc": "A spear of void that pierces, 250%."},
	# --- hunt ---
	"arrow_shot": {"name": "Arrow", "school": "hunt", "effect": "bolt", "mult": 1.5, "count": 1, "speed": 760.0, "cd": 1.5, "icon": "res://assets/arrow.png", "desc": "A swift arrow, 150%."},
	"triple_shot": {"name": "Triple Shot", "school": "hunt", "effect": "bolt", "mult": 0.75, "count": 3, "spread": 0.22, "speed": 700.0, "cd": 2.6, "icon": "res://assets/icon_scattershot.png", "desc": "Three arrows at once."},
	"piercing_arrow": {"name": "Piercing Arrow", "school": "hunt", "effect": "bolt", "mult": 2.1, "count": 1, "speed": 900.0, "pierce": true, "cd": 3.6, "icon": "res://assets/icon_lance.png", "desc": "An arrow that pierces, 210%."},
	"fang_rush": {"name": "Fang Rush", "school": "hunt", "effect": "nova", "mult": 2.0, "radius": 120.0, "cd": 6.0, "icon": "res://assets/icon_rend.png", "desc": "A savage strike around you, 200%."},
	"hunter_mark": {"name": "Hunter's Mark", "school": "hunt", "effect": "rend", "mult": 2.9, "range": 260.0, "heal": 0.08, "cd": 6.5, "icon": "res://assets/icon_rend.png", "desc": "Marks and tears the nearest foe, 290%."},
	# --- holy ---
	"smite": {"name": "Smite", "school": "holy", "effect": "nova", "mult": 1.5, "radius": 140.0, "cd": 5.0, "icon": "res://assets/icon_nova.png", "desc": "A burst of light, 150%."},
	"radiance": {"name": "Radiance", "school": "holy", "effect": "nova", "mult": 1.2, "radius": 180.0, "heal": 16.0, "cd": 7.0, "icon": "res://assets/icon_siphon.png", "desc": "Light burns foes and heals 16."},
	"judgment": {"name": "Judgment", "school": "holy", "effect": "rend", "mult": 3.0, "range": 250.0, "heal": 0.1, "cd": 7.0, "icon": "res://assets/icon_rend.png", "desc": "Strikes the nearest foe for 300%."},
	"sanctuary": {"name": "Sanctuary", "school": "holy", "effect": "nova", "mult": 0.6, "radius": 150.0, "heal": 30.0, "cd": 10.0, "icon": "res://assets/icon_heart.png", "desc": "A holy ring: 60% damage, heal 30."},
	"holy_lance": {"name": "Holy Lance", "school": "holy", "effect": "bolt", "mult": 2.2, "count": 1, "speed": 860.0, "pierce": true, "cd": 3.8, "icon": "res://assets/icon_lance.png", "desc": "A spear of light that pierces, 220%."},
	# --- apex skills: only drafted once the Ring reaches level 6 ---
	"army_of_the_dead": {"name": "Army of the Dead", "school": "bone", "tier": 2, "effect": "summon", "kind": "mixed", "count": 3, "cd": 20.0, "icon": "res://assets/icon_host.png", "desc": "Raise three minions at once. Apex skill."},
	"crimson_cathedral": {"name": "Crimson Cathedral", "school": "blood", "tier": 2, "effect": "nova", "mult": 1.25, "radius": 260.0, "leech": 0.4, "cd": 10.0, "icon": "res://assets/icon_siphon.png", "desc": "A vast blood dome: 125% damage in 260 range, heals 40%. Apex skill."},
	"titans_fall": {"name": "Titan's Fall", "school": "iron", "tier": 2, "effect": "nova", "mult": 2.6, "radius": 230.0, "cd": 9.0, "icon": "res://assets/icon_nova.png", "desc": "Shatter the ground for 260% in 230 range. Apex skill."},
	"pyre": {"name": "Pyre", "school": "ember", "tier": 2, "effect": "nova", "mult": 1.8, "radius": 230.0, "cd": 8.0, "icon": "res://assets/icon_nova.png", "desc": "A funeral pyre: 180% in 230 range. Apex skill."},
	"nightfall": {"name": "Nightfall", "school": "shadow", "tier": 2, "effect": "rend", "mult": 3.4, "range": 300.0, "heal": 0.15, "cd": 7.0, "icon": "res://assets/icon_rend.png", "desc": "Strikes the nearest foe for 340%, healing 15%. Apex skill."},
	"volley_of_fangs": {"name": "Volley of Fangs", "school": "hunt", "tier": 2, "effect": "bolt", "mult": 0.9, "count": 5, "spread": 0.42, "speed": 820.0, "cd": 5.0, "icon": "res://assets/icon_volley.png", "desc": "Five piercing arrows in a wide fan. Apex skill."},
	"rapture": {"name": "Rapture", "school": "holy", "tier": 2, "effect": "nova", "mult": 2.2, "radius": 200.0, "heal": 25.0, "cd": 9.0, "icon": "res://assets/icon_siphon.png", "desc": "Light erupts: 220% in 200 range, heals 25. Apex skill."},
	# --- second-wave school spells (v1.5) ---
	"grave_tide": {"name": "Grave Tide", "school": "bone", "tier": 1, "effect": "nova", "mult": 1.0, "radius": 185.0, "leech": 0.25, "cd": 8.0, "icon": "res://assets/icon_nova.png", "desc": "A tide of bone chips: 100% in 185 range, heals 25% of it."},
	"blood_pact": {"name": "Blood Pact", "school": "blood", "tier": 1, "effect": "nova", "mult": 1.35, "radius": 155.0, "leech": 0.35, "cd": 7.0, "icon": "res://assets/icon_drain.png", "desc": "Spend your own blood: 135% around you, heal 35% of the damage."},
	"iron_bulwark": {"name": "Iron Bulwark", "school": "iron", "tier": 1, "effect": "nova", "mult": 0.7, "radius": 170.0, "heal": 22.0, "cd": 9.0, "icon": "res://assets/icon_host.png", "desc": "Slam the ground: 70% around you and heal 22."},
	"cinder_lance": {"name": "Cinder Lance", "school": "ember", "tier": 1, "effect": "bolt", "mult": 1.7, "pierce": true, "speed": 720.0, "cd": 4.0, "icon": "res://assets/icon_lance.png", "desc": "A piercing spear of fire for 170%."},
	"night_terrors": {"name": "Night Terrors", "school": "shadow", "tier": 1, "effect": "bolt", "mult": 0.75, "count": 3, "spread": 0.5, "cd": 4.5, "icon": "res://assets/icon_scattershot.png", "desc": "Three shadow darts in a fan, 75% each."},
	"hunters_volley": {"name": "Hunter's Volley", "school": "hunt", "tier": 1, "effect": "bolt", "mult": 0.7, "count": 4, "spread": 0.44, "cd": 4.5, "icon": "res://assets/icon_volley.png", "desc": "Four arrows fan out, 70% each."},
	"blessed_ground": {"name": "Blessed Ground", "school": "holy", "tier": 1, "effect": "nova", "mult": 0.6, "radius": 190.0, "heal": 30.0, "cd": 10.0, "icon": "res://assets/icon_heart.png", "desc": "Consecrate the ground: 60% around you and heal 30."},
	# --- ring spells: the Ring's own necromancy, drafted once the Ring reaches level 6 ---
	"bind_dead": {"name": "Bind the Dead", "school": "ring", "tier": 2, "effect": "bind", "cd": 20.0, "icon": "res://assets/icon_raise.png", "desc": "Ring spell. Binds your nearest risen minion into your permanent party — it walks with you across floors."},
	"harvest_souls": {"name": "Harvest Souls", "school": "ring", "tier": 2, "effect": "nova", "mult": 1.2, "radius": 220.0, "leech": 0.5, "cd": 9.0, "icon": "res://assets/icon_drain.png", "desc": "Ring spell. Drains 120% from all nearby foes and heals 50% of it."},
	"ring_pulse": {"name": "Ring Pulse", "school": "ring", "tier": 2, "effect": "nova", "mult": 1.0, "radius": 300.0, "cd": 10.0, "icon": "res://assets/icon_nova.png", "desc": "Ring spell. A shockwave of Ring light hits everything within 300 for 100%."},
	"death_gate": {"name": "Death Gate", "school": "ring", "tier": 2, "effect": "rend", "mult": 4.0, "range": 320.0, "heal": 0.2, "cd": 8.0, "icon": "res://assets/icon_rend.png", "desc": "Ring spell. Tears the nearest foe for 400% and heals 20%."},
	"soul_chains": {"name": "Soul Chains", "school": "ring", "tier": 2, "effect": "bolt", "mult": 1.0, "count": 3, "spread": 0.6, "speed": 700.0, "pierce": true, "cd": 5.0, "icon": "res://assets/icon_lance.png", "desc": "Ring spell. Three piercing chains fan out, 100% each."},
}

# --- Relics: unique run-long artifacts (no stacks, no rarity rolls) ------------

const RELICS := {
	"ashen_heart": {"name": "Ashen Heart", "desc": "+40 maximum health."},
	"grave_lens": {"name": "Grave Lens", "desc": "+20% skill damage."},
	"soul_anchor": {"name": "Soul Anchor", "desc": "+30% souls from kills."},
	"iron_ring": {"name": "Iron Ring", "desc": "Take 10% less damage."},
	"blood_vial": {"name": "Blood Vial", "desc": "Every kill restores 2 health."},
	"swift_iron": {"name": "Swift Iron", "desc": "+10% movement speed."},
	"bone_crown": {"name": "Bone Crown", "desc": "+10% critical strike chance."},
	"ring_attunement": {"name": "Ring Attunement", "desc": "+50% Ring experience."},
	"legion_seal": {"name": "Legion Seal", "desc": "+1 maximum raised minion."},
	"echoing_ring": {"name": "Echoing Ring", "desc": "+15% chance a skill ignores its cooldown."},
	"hollow_heart": {"name": "Hollow Heart", "desc": "Steal 15% of melee damage as health."},
	"death_march": {"name": "Death March", "desc": "+1 maximum party member."},
	"cinder_ward": {"name": "Cinder Ward", "desc": "Enemies that touch you take 12 damage."},
	"soul_lantern": {"name": "Soul Lantern", "desc": "Regenerate 1% of max health per second."},
	"ring_of_ruin": {"name": "Ring of Ruin", "desc": "+25% damage dealt."},
	"quiet_step": {"name": "Quiet Step", "desc": "-15% blink cooldown."},
}

const RELIC_IDS := ["ashen_heart", "grave_lens", "soul_anchor", "iron_ring", "blood_vial", "swift_iron", "bone_crown", "ring_attunement", "legion_seal", "echoing_ring", "hollow_heart", "death_march", "cinder_ward", "soul_lantern", "ring_of_ruin", "quiet_step"]

# --- Items: one-use consumables (press G / left stick click) -------------------

const ITEMS := {
	"health_flask": {"name": "Health Flask", "desc": "Restores 40% of your maximum health.", "icon": "res://assets/icon_heart.png"},
	"soul_bomb": {"name": "Soul Bomb", "desc": "Deals 70 damage to every enemy in the room.", "icon": "res://assets/icon_nova.png"},
	"bone_charm": {"name": "Bone Charm", "desc": "Raises two minions for free.", "icon": "res://assets/icon_raise.png"},
	"ring_shard": {"name": "Ring Shard", "desc": "Grants 80 Ring experience.", "icon": "res://assets/icon_essence.png"},
	"grave_ward": {"name": "Grave Ward", "desc": "Grants 2.5 seconds of invulnerability.", "icon": "res://assets/icon_dash.png"},
}

const ITEM_IDS := ["health_flask", "soul_bomb", "bone_charm", "ring_shard", "grave_ward"]
const MAX_ITEMS := 3

const COMPANION_POOL := [
	{"name": "Sera the Ash", "klass": "Knight", "hp": 80.0, "dmg": 12.0, "speed": 120.0, "tint": Color(0.85, 0.78, 0.6)},
	{"name": "Vell the Quick", "klass": "Rogue", "hp": 55.0, "dmg": 10.0, "speed": 160.0, "tint": Color(0.6, 0.85, 0.75)},
	{"name": "Brother Otho", "klass": "Cleric", "hp": 65.0, "dmg": 8.0, "speed": 115.0, "tint": Color(0.95, 0.9, 0.7)},
	{"name": "Mira Cinder", "klass": "Pyromancer", "hp": 50.0, "dmg": 14.0, "speed": 130.0, "tint": Color(0.95, 0.55, 0.4)},
	{"name": "Kael the Wild", "klass": "Ranger", "hp": 60.0, "dmg": 11.0, "speed": 145.0, "tint": Color(0.65, 0.9, 0.55)},
	{"name": "Brann Stonefist", "klass": "Barbarian", "hp": 95.0, "dmg": 13.0, "speed": 110.0, "tint": Color(0.9, 0.6, 0.45)},
	{"name": "Sable Ash", "klass": "Sorcerer", "hp": 52.0, "dmg": 15.0, "speed": 125.0, "tint": Color(0.7, 0.6, 1.0)},
	{"name": "Corvin the Pale", "klass": "Wretch", "hp": 58.0, "dmg": 12.0, "speed": 135.0, "tint": Color(0.8, 0.85, 0.8)},
]

var bearer_id: String = "lich"
var pending_start_floor: int = 1
var boons_to_pick: int = 0

var boons: Array[String] = []
var skills: Array[String] = []
var minion_cap: int = 2
var souls_mult: float = 1.0
var melee_mult: float = 1.0
var lifesteal: float = 0.0
var spell_cd_mult: float = 1.0
var dash_cd_mult: float = 1.0
var thorns: float = 0.0
var bolt_extra: int = 0
var max_hp_bonus: float = 0.0
var move_mult: float = 1.0
var spell_mult: float = 1.0
var damage_dealt_mult: float = 1.0
var damage_taken_mult: float = 1.0
var crit_bonus: float = 0.0
var blink_mult: float = 1.0
var kill_heal: float = 0.0
var attack_cd_mult: float = 1.0
var arcane_echo_chance: float = 0.0
var essence_mult: float = 1.0
var attack_flat: float = 0.0
var ring_xp_mult: float = 1.0

var ring_level: int = 1
var ring_xp: int = 0
var born_slots: int = 1
var slot_bonus: int = 0
var skill_levels: Dictionary = {}
var mutation_chance: float = 0.22
var heavy_mutation_chance: float = 0.05
var party_mutation_chance: float = 0.18
var debug_force_slots: int = -1
var debug_open_slots: int = -1
var pending_skill_picks: int = 0
var pending_boon_picks: int = 0
var party: Array[Dictionary] = []
var omen: String = "none"
var forced_skill_choice: String = ""
var skill_leech: float = 0.0
var blink_shock: float = 0.0
var revives_left: int = 0
var minion_dmg_mult: float = 1.0
var minion_hp_mult: float = 1.0
var relics: Array[String] = []
var items: Array[String] = []
var party_max: int = PARTY_BASE_MAX
var raise_chance: float = 0.0
var regen_per_sec: float = 0.0

# --- Floor omens ---------------------------------------------------------------

func omen_data() -> Dictionary:
	return RoomGenerator.omen_data(omen)

func omen_name() -> String:
	return str(omen_data().get("name", "Still Air"))

func omen_desc() -> String:
	return str(omen_data().get("desc", ""))

func omen_mult(key: String) -> float:
	return float(omen_data().get(key, 1.0))

func omen_souls_mult() -> float:
	return omen_mult("souls")

func omen_xp_mult() -> float:
	return omen_mult("xp")

func omen_cd_mult() -> float:
	return omen_mult("cd") * omen_mult("player_cd")

func _ready() -> void:
	reset()

func reset() -> void:
	boons.clear()
	boons_to_pick = 0
	skills.clear()
	minion_cap = 2
	souls_mult = 1.0
	melee_mult = 1.0
	lifesteal = 0.0
	spell_cd_mult = 1.0
	dash_cd_mult = 1.0
	thorns = 0.0
	bolt_extra = 0
	max_hp_bonus = 0.0
	move_mult = 1.0
	spell_mult = 1.0
	damage_dealt_mult = 1.0
	damage_taken_mult = 1.0
	crit_bonus = 0.0
	blink_mult = 1.0
	kill_heal = 0.0
	attack_cd_mult = 1.0
	arcane_echo_chance = 0.0
	essence_mult = 1.0
	attack_flat = 0.0
	ring_xp_mult = 1.0
	ring_level = 1
	ring_xp = 0
	pending_skill_picks = 0
	pending_boon_picks = 0
	party.clear()
	omen = "none"
	forced_skill_choice = ""
	skill_leech = 0.0
	blink_shock = 0.0
	revives_left = 0
	minion_dmg_mult = 1.0
	minion_hp_mult = 1.0
	relics.clear()
	items.clear()
	party_max = PARTY_BASE_MAX
	raise_chance = 0.0
	regen_per_sec = 0.0
	skill_levels.clear()
	_apply_bearer()
	_roll_capacity()
	var start: String = str(bearer_data().get("start_skill", "bone_bolt"))
	if SKILLS.has(start):
		skills.append(start)
		skill_levels[start] = 1
	# Extra starting skills exist only through mutation, and only from the class's
	# own school — never the Ring's school.
	var extra: int = maxi(0, mini(1 + slot_bonus, born_slots) - 1)
	var class_pool: Array = class_start_pool()
	for i in range(extra):
		if class_pool.is_empty():
			break
		var pick: String = str(class_pool[randi_range(0, class_pool.size() - 1)])
		class_pool.erase(pick)
		if skills.has(pick):
			continue
		skills.append(pick)
		skill_levels[pick] = 1
	skills_changed.emit()

# Tier-1 skills of the bearer's own class school (never the Ring's spells).
func class_start_pool() -> Array:
	var out: Array = []
	var school: String = bearer_school()
	for id in SKILLS.keys():
		if str(SKILLS[id].get("school", "")) != school:
			continue
		if int(SKILLS[id].get("tier", 1)) != 1:
			continue
		if not skills.has(str(id)):
			out.append(str(id))
	return out

# The Ring cannot raise a mortal past the gift they were born with: each bearer
# arrives with a floor-scaled norm of skill slots, a class tendency, and a small
# chance of mutation (+1, rarely +2 slots and that many extra starting skills).
func _roll_capacity() -> void:
	if debug_force_slots >= 0:
		born_slots = clampi(debug_force_slots, 1, MAX_SKILL_SLOTS)
		slot_bonus = 0
		return
	slot_bonus = 0
	var roll: float = randf()
	if roll < heavy_mutation_chance:
		slot_bonus = 2
	elif roll < heavy_mutation_chance + mutation_chance:
		slot_bonus = 1
	var norm: int = 1 + int(clampi(pending_start_floor, 1, RoomGenerator.FLOOR_COUNT) / 20)
	var cls: int = int(bearer_data().get("slots", 0))
	born_slots = clampi(norm + cls + slot_bonus, 1, MAX_SKILL_SLOTS)

func is_mutated() -> bool:
	return slot_bonus > 0

func slot_norm(floor_index: int) -> int:
	return 1 + int(clampi(floor_index, 1, RoomGenerator.FLOOR_COUNT) / 20)

func _apply_bearer() -> void:
	var b: Dictionary = BEARERS.get(bearer_id, BEARERS["lich"])
	max_hp_bonus += float(b.get("hp", 0.0))
	attack_flat += float(b.get("attack", 0.0))
	move_mult *= float(b.get("move", 1.0))
	spell_mult *= float(b.get("spell", 1.0))
	attack_cd_mult *= float(b.get("attack_cd", 1.0))
	crit_bonus += float(b.get("crit", 0.0))
	blink_mult *= float(b.get("blink", 1.0))
	damage_taken_mult *= float(b.get("damage_taken", 1.0))
	party_max += int(b.get("party", 0))

func set_bearer(id: String) -> bool:
	if not BEARERS.has(id):
		return false
	bearer_id = id
	reset()
	return true

func roll_bearer() -> String:
	var roll: int = randi_range(0, BEARER_ORDER.size() - 1)
	bearer_id = str(BEARER_ORDER[roll])
	return bearer_id

func start_run(id: String, start_floor: int) -> void:
	bearer_id = id if BEARERS.has(id) else "lich"
	pending_start_floor = clampi(start_floor, 1, RoomGenerator.FLOOR_COUNT)
	reset()
	build_party(pending_start_floor)

func bearer_name() -> String:
	return str(bearer_data().get("name", "The Lich"))

func bearer_school() -> String:
	return str(bearer_data().get("school", "bone"))

func bearer_data() -> Dictionary:
	return BEARERS.get(bearer_id, BEARERS["lich"])

func bearer_sprite() -> String:
	var path: String = "res://assets/class_%s.png" % bearer_id
	if ResourceLoader.exists(path):
		return path
	return "res://assets/human.png"

func school_color(school: String = "") -> Color:
	var s: String = school if school != "" else bearer_school()
	match s:
		"bone":
			return Color(0.85, 0.95, 1.0)
		"blood":
			return Color(1.0, 0.35, 0.45)
		"iron":
			return Color(0.8, 0.85, 1.0)
		"ember":
			return Color(1.0, 0.55, 0.2)
		"shadow":
			return Color(0.6, 0.4, 1.0)
		"hunt":
			return Color(0.7, 0.95, 0.6)
		"holy":
			return Color(1.0, 0.95, 0.6)
		"ring":
			return Color(1.0, 0.8, 0.4)
	return Color(0.7, 0.7, 1.0)

func attack_style() -> String:
	match bearer_id:
		"knight", "barbarian", "berserker":
			return "heavy"
		"rogue", "duelist", "ranger":
			return "quick"
		"pyromancer", "sorcerer", "wretch", "cleric", "necromancer", "lich":
			return "arcane"
	return "steady"

func school_name(school: String = "") -> String:
	var s: String = school if school != "" else bearer_school()
	return str(SCHOOL_NAMES.get(s, s))

# --- The Ring's leveling ------------------------------------------------------

func ring_xp_needed() -> int:
	if ring_level >= RING_MAX_LEVEL:
		return 0
	return RING_XP_BASE + RING_XP_STEP * (ring_level - 1)

func ring_progress() -> float:
	var need: int = ring_xp_needed()
	if need <= 0:
		return 1.0
	return clampf(float(ring_xp) / float(need), 0.0, 1.0)

func add_ring_xp(amount: int) -> void:
	if ring_level >= RING_MAX_LEVEL:
		return
	ring_xp += int(round(float(amount) * ring_xp_mult))
	while ring_level < RING_MAX_LEVEL and ring_xp >= ring_xp_needed():
		ring_xp -= ring_xp_needed()
		ring_level += 1
		_apply_level_gain(ring_level)

func _apply_level_gain(level: int) -> void:
	max_hp_bonus += RING_HP_PER_LEVEL
	attack_flat += RING_ATTACK_PER_LEVEL
	spell_mult += RING_SPELL_PER_LEVEL
	# The Ring can only offer drafts while the mortal still has unfilled born slots.
	# It can never add a button: born_slots is the hard cap.
	if SKILL_SLOTS_BY_LEVEL.has(level) and (skills.size() + pending_skill_picks) < born_slots:
		pending_skill_picks += 1
	if BOON_PICK_LEVELS.has(level):
		pending_boon_picks += 1
	ring_leveled.emit(level)

func _ring_slots_at(level: int) -> int:
	var count: int = 0
	for lv in SKILL_SLOTS_BY_LEVEL:
		if level >= int(lv):
			count += 1
	return count

# Usable buttons = the mortal's born capacity, immediately. Ring levels only
# open drafts to fill empty buttons; they never create new ones.
func _usable_slots(_level: int) -> int:
	if debug_open_slots >= 0:
		return clampi(debug_open_slots, 1, MAX_SKILL_SLOTS)
	return clampi(born_slots, 1, MAX_SKILL_SLOTS)

func skill_slot_count() -> int:
	return clampi(_usable_slots(ring_level), 1, MAX_SKILL_SLOTS)

func form_stage() -> int:
	if ring_level >= 7:
		return 3
	if ring_level >= 5:
		return 2
	if ring_level >= 3:
		return 1
	return 0

func form_name() -> String:
	match form_stage():
		3:
			return "Lich"
		2:
			return "Hollowed"
		1:
			return "Marked"
	return "Mortal"

# --- Skills -------------------------------------------------------------------

func skill_data(id: String) -> Dictionary:
	if SKILLS.has(id):
		return SKILLS[id]
	return {}

func skill_name(id: String) -> String:
	return str(skill_data(id).get("name", id))

func skill_desc(id: String) -> String:
	return str(skill_data(id).get("desc", ""))

func skill_cd(id: String) -> float:
	return float(skill_data(id).get("cd", 2.0))

func skill_icon(id: String) -> String:
	return str(skill_data(id).get("icon", "res://assets/icon_bolt.png"))

func skill_school(id: String) -> String:
	return str(skill_data(id).get("school", "bone"))

func learn_skill(id: String) -> bool:
	if not SKILLS.has(id):
		return false
	if skills.has(id):
		return upgrade_skill(id)
	if skills.size() >= MAX_SKILL_SLOTS or skills.size() >= skill_slot_count():
		return false
	skills.append(id)
	skill_levels[id] = 1
	skills_changed.emit()
	return true

# Skill levels: drafting a skill you already know refines it (max level 3):
# +30% power per level, -8% cooldown per level, +1 projectile at levels 2 and 3.
func skill_level(id: String) -> int:
	return int(skill_levels.get(id, 1))

func skill_power(id: String) -> float:
	return 1.0 + 0.3 * float(maxi(0, skill_level(id) - 1))

func skill_cd_now(id: String) -> float:
	var lv: int = maxi(1, skill_level(id))
	return skill_cd(id) * (1.0 - 0.08 * float(lv - 1))

func can_upgrade(id: String) -> bool:
	return skills.has(id) and skill_level(id) < SKILL_MAX_LEVEL

func upgrade_skill(id: String) -> bool:
	if not SKILLS.has(id) or not skills.has(id):
		return false
	var lv: int = skill_level(id)
	if lv >= SKILL_MAX_LEVEL:
		return false
	skill_levels[id] = lv + 1
	skills_changed.emit()
	return true

func knows_skill(id: String) -> bool:
	return skills.has(id)

# Unlearned skills that branch from the bearer's starting skill (same school).
# Apex (tier 2) skills only enter the pool once the Ring reaches level 6.
func available_skill_ids() -> Array:
	var out: Array = []
	var school: String = bearer_school()
	var max_tier: int = 2 if ring_level >= 6 else 1
	for id in SKILLS.keys():
		var sk_school: String = str(SKILLS[id].get("school", ""))
		if sk_school != school and sk_school != "ring":
			continue
		if sk_school == "ring" and ring_level < 6:
			continue
		if not skills.has(str(id)) and int(SKILLS[id].get("tier", 1)) <= max_tier:
			out.append(id)
	return out

func roll_skill_choices(count: int) -> Array:
	var pool: Array = available_skill_ids()
	# With every born button filled, drafts may only refine known skills.
	if skills.size() >= skill_slot_count():
		pool.clear()
	var upgrades: Array = []
	for id in skills:
		if can_upgrade(str(id)):
			upgrades.append(str(id))
	var out: Array = []
	if forced_skill_choice != "":
		var echo: String = forced_skill_choice
		forced_skill_choice = ""
		if SKILLS.has(echo) and not skills.has(echo) and not out.has(echo):
			out.append(echo)
			pool.erase(echo)
	# One refinement option is offered most drafts so skills can grow to level 3.
	if not upgrades.is_empty() and out.size() < count:
		var u_idx: int = randi_range(0, upgrades.size() - 1)
		out.append(upgrades[u_idx])
		upgrades.remove_at(u_idx)
	while out.size() < count and not pool.is_empty():
		var pick: int = randi_range(0, pool.size() - 1)
		out.append(pool[pick])
		pool.remove_at(pick)
	while out.size() < count and not upgrades.is_empty():
		var u2: int = randi_range(0, upgrades.size() - 1)
		out.append(upgrades[u2])
		upgrades.remove_at(u2)
	return out

func last_skill() -> String:
	if skills.is_empty():
		return ""
	return str(skills[skills.size() - 1])

# --- Boons -------------------------------------------------------------------

func boon_stacks(id: String) -> int:
	var n := 0
	for b in boons:
		if b == id:
			n += 1
	return n

func boon_max(id: String) -> int:
	if BOONS.has(id):
		return int(BOONS[id].get("max", 1))
	return 0

func boon_rarity(id: String) -> String:
	if BOONS.has(id):
		return str(BOONS[id].get("rarity", "common"))
	return "common"

func boon_color(id: String) -> Color:
	return RARITY_COLORS.get(boon_rarity(id), RARITY_COLORS["common"])

func available_ids() -> Array:
	var out: Array = []
	for id in BOONS.keys():
		if boon_stacks(str(id)) < boon_max(str(id)):
			out.append(id)
	return out

func has_boon(id: String) -> bool:
	return boons.has(id)

func boon_name(id: String) -> String:
	if BOONS.has(id):
		return str(BOONS[id]["name"])
	return id

func boon_desc(id: String) -> String:
	if BOONS.has(id):
		return str(BOONS[id]["desc"])
	return ""

func add_boon(id: String) -> bool:
	if not BOONS.has(id):
		return false
	if boon_stacks(id) >= boon_max(id):
		return false
	boons.append(id)
	match id:
		"bone_splinter":
			melee_mult += 0.25
		"grave_hunger":
			lifesteal += 0.12
		"swift_shroud":
			move_mult += 0.12
		"twin_bolt":
			bolt_extra += 1
		"legion":
			minion_cap += 1
		"soul_feast":
			souls_mult += 0.25
		"ember_ward":
			thorns += 8.0
		"vitality":
			max_hp_bonus += 20.0
		"runic_mastery":
			spell_cd_mult = maxf(0.5, spell_cd_mult * 0.9)
		"deaths_momentum":
			dash_cd_mult = maxf(0.4, dash_cd_mult * 0.85)
		"bone_plating":
			damage_taken_mult = maxf(0.5, damage_taken_mult * 0.93)
		"blood_pact":
			spell_mult += 0.2
		"keen_eye":
			crit_bonus += 0.06
		"blink_reaver":
			blink_mult += 0.5
		"corpse_tithe":
			kill_heal += 3.0
		"quickened_hex":
			attack_cd_mult = maxf(0.5, attack_cd_mult * 0.88)
		"glass_cannon":
			damage_dealt_mult += 0.4
			damage_taken_mult += 0.2
		"arcane_echo":
			arcane_echo_chance += 0.2
		"grave_tithe":
			essence_mult += 0.2
		"grave_attunement":
			ring_xp_mult += 0.25
		"second_wind":
			pass
		"vampiric_rite":
			skill_leech += 0.04
		"blink_shock":
			blink_shock += 25.0
		"undying":
			revives_left += 1
		"minion_lord":
			minion_dmg_mult += 0.3
			minion_hp_mult += 0.2
		"haste":
			move_mult += 0.08
			attack_cd_mult = maxf(0.5, attack_cd_mult * 0.94)
		"grave_binding":
			raise_chance += 0.15
	boons_changed.emit()
	return true

func roll_boon_choices(count: int) -> Array:
	var pool: Array = available_ids()
	var out: Array = []
	while out.size() < count and not pool.is_empty():
		var total: int = 0
		for id in pool:
			total += int(RARITY_WEIGHTS.get(boon_rarity(str(id)), 10))
		var pick_roll: int = randi_range(1, maxi(total, 1))
		var acc: int = 0
		var chosen: String = str(pool[0])
		for id in pool:
			acc += int(RARITY_WEIGHTS.get(boon_rarity(str(id)), 10))
			if pick_roll <= acc:
				chosen = str(id)
				break
		out.append(chosen)
		pool.erase(chosen)
	return out

const PARTY_CLASSES := ["knight", "pyromancer", "rogue", "ranger", "cleric", "barbarian", "wretch", "duelist", "necromancer", "sorcerer", "berserker"]
const PARTY_LOOK_COUNT := 36

func random_look_sprite(used_looks: Array) -> String:
	var pool: Array = []
	for i in range(PARTY_LOOK_COUNT):
		if not used_looks.has(i):
			pool.append(i)
	if pool.is_empty():
		for i in range(PARTY_LOOK_COUNT):
			pool.append(i)
	var idx: int = int(pool[randi_range(0, pool.size() - 1)])
	used_looks.append(idx)
	return "res://assets/adv_%02d.png" % idx

# Party members have no names: a random class, one or two of its skills, and a
# look of their own. Looks are picked from 36 generated adventurer sprites so no
# two members of a party look alike.
func random_companion(used_classes: Array, used_looks: Array, floor_index: int) -> Dictionary:
	var pool: Array = []
	for cid in PARTY_CLASSES:
		if not used_classes.has(cid):
			pool.append(cid)
	if pool.is_empty():
		pool = PARTY_CLASSES.duplicate()
	var cid: String = str(pool[randi_range(0, pool.size() - 1)])
	used_classes.append(cid)
	var b: Dictionary = BEARERS.get(cid, BEARERS["knight"])
	var mult: float = 1.0 + 0.085 * float(clampi(floor_index, 1, RoomGenerator.FLOOR_COUNT) - 1)
	var school: String = str(b.get("school", "iron"))
	var sch_pool: Array = []
	for id in SKILLS.keys():
		if str(SKILLS[id].get("school", "")) == school and int(SKILLS[id].get("tier", 1)) == 1:
			sch_pool.append(str(id))
	var picked_skills: Array = []
	var n_skills: int = 1 + (1 if randf() < 0.5 else 0)
	while picked_skills.size() < n_skills and not sch_pool.is_empty():
		var pi: int = randi_range(0, sch_pool.size() - 1)
		picked_skills.append(sch_pool[pi])
		sch_pool.remove_at(pi)
	return {
		"klass": str(b.get("name", "Adventurer")).replace("The ", ""),
		"class_id": cid,
		"hp": clampf((68.0 + float(b.get("hp", 0.0))) * mult, 45.0, 3200.0),
		"dmg": clampf((9.0 + maxf(float(b.get("attack", 0.0)), 0.0) * 0.8 + float(b.get("spell", 1.0) - 1.0) * 25.0) * mult, 7.0, 900.0),
		"speed": 110.0 + 22.0 * (float(b.get("move", 1.0)) - 0.85),
		"tint": Color(1, 1, 1, 1),
		"sprite": random_look_sprite(used_looks),
		"skills": picked_skills,
		"source": "companion",
	}

# --- Party -------------------------------------------------------------------

func build_party(start_floor: int) -> void:
	party.clear()
	var count: int = party_size_for_floor(start_floor) + int(bearer_data().get("party", 0))
	# Lone delving is the norm on the first floors; sometimes a friend comes too.
	if randf() < party_mutation_chance:
		count += 1
	count = clampi(count, 0, party_max)
	if count <= 0:
		return
	var used_classes: Array = []
	var used_looks: Array = []
	for i in range(count):
		var member: Dictionary = random_companion(used_classes, used_looks, start_floor)
		member["alive"] = true
		member["index"] = party.size()
		party.append(member)

# How many companions the dungeon sends with a mortal at this depth (before
# class bonuses and the occasional companion).
func party_size_for_floor(floor_index: int) -> int:
	var f: int = clampi(floor_index, 1, RoomGenerator.FLOOR_COUNT)
	if f < 10:
		return 0
	if f < 25:
		return 1
	if f < 45:
		return 2
	if f < 70:
		return 3
	return 4

func alive_party() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in party:
		if bool(m.get("alive", true)):
			out.append(m)
	return out

func party_member_died(index: int) -> void:
	if index >= 0 and index < party.size():
		party[index]["alive"] = false
	party_changed.emit()

func party_size() -> int:
	return alive_party().size()

func add_party_member(member: Dictionary) -> bool:
	if party.size() >= party_max:
		return false
	var m: Dictionary = member.duplicate(true)
	m["alive"] = true
	m["index"] = party.size()
	if not m.has("source"):
		m["source"] = "raised"
	party.append(m)
	party_changed.emit()
	return true

# Chance (Grave Binding boon) for a defeated enemy to join the party as a risen ally.
func try_raise_dead(enemy_name: String, hp: float, dmg: float, speed: float, tint: Color) -> bool:
	if raise_chance <= 0.0:
		return false
	if party.size() >= party_max:
		return false
	if randf() > raise_chance:
		return false
	var member := {
		"name": "Risen " + enemy_name,
		"klass": "Risen",
		"hp": maxf(30.0, hp * 0.6),
		"dmg": maxf(6.0, dmg * 0.7),
		"speed": speed,
		"tint": tint.lerp(Color(0.55, 0.75, 0.55, 1.0), 0.5),
		"source": "raised",
		"sprite": RoomGenerator.enemy_sprite(enemy_name),
	}
	return add_party_member(member)

# Used by the "Bind the Dead" Ring spell.
func bind_minion_member(kind: String, hp: float, dmg: float, speed: float, tint: Color) -> bool:
	var member := {
		"name": "Bound " + kind,
		"klass": kind,
		"hp": maxf(45.0, hp),
		"dmg": maxf(8.0, dmg),
		"speed": speed,
		"tint": tint.lerp(Color(0.6, 0.8, 0.6, 1.0), 0.4),
		"source": "bound",
	}
	return add_party_member(member)

# --- Relics --------------------------------------------------------------------

func relic_data(id: String) -> Dictionary:
	if RELICS.has(id):
		return RELICS[id]
	return {}

func has_relic(id: String) -> bool:
	return relics.has(id)

func add_relic(id: String) -> bool:
	if not RELICS.has(id) or relics.has(id):
		return false
	relics.append(id)
	match id:
		"ashen_heart":
			max_hp_bonus += 40.0
		"grave_lens":
			spell_mult += 0.2
		"soul_anchor":
			souls_mult += 0.3
		"iron_ring":
			damage_taken_mult = maxf(0.4, damage_taken_mult * 0.9)
		"blood_vial":
			kill_heal += 2.0
		"swift_iron":
			move_mult += 0.1
		"bone_crown":
			crit_bonus += 0.1
		"ring_attunement":
			ring_xp_mult += 0.5
		"legion_seal":
			minion_cap += 1
		"echoing_ring":
			arcane_echo_chance += 0.15
		"hollow_heart":
			lifesteal += 0.15
		"death_march":
			party_max += 1
		"cinder_ward":
			thorns += 12.0
		"soul_lantern":
			regen_per_sec += 0.01
		"ring_of_ruin":
			damage_dealt_mult += 0.25
		"quiet_step":
			dash_cd_mult = maxf(0.4, dash_cd_mult * 0.85)
	boons_changed.emit()
	return true

func roll_relic_choice() -> String:
	var pool: Array = []
	for id in RELIC_IDS:
		if not relics.has(id):
			pool.append(id)
	if pool.is_empty():
		return ""
	return str(pool[randi_range(0, pool.size() - 1)])

# --- Items ---------------------------------------------------------------------

func item_data(id: String) -> Dictionary:
	if ITEMS.has(id):
		return ITEMS[id]
	return {}

func item_name(id: String) -> String:
	return str(item_data(id).get("name", id))

func item_icon(id: String) -> String:
	return str(item_data(id).get("icon", "res://assets/icon_heart.png"))

func add_item(id: String) -> bool:
	if not ITEMS.has(id):
		return false
	if items.size() >= MAX_ITEMS:
		return false
	items.append(id)
	boons_changed.emit()
	return true

func consume_item(id: String) -> bool:
	var idx: int = items.find(id)
	if idx < 0:
		return false
	items.remove_at(idx)
	boons_changed.emit()
	return true

func roll_item_choice() -> String:
	return str(ITEM_IDS[randi_range(0, ITEM_IDS.size() - 1)])
