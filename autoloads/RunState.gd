extends Node

# Run-scoped state: bearer (class), boons with rarity + stack limits, spell
# loadout and all derived modifiers. Reset at the start of each run.

const RARITY_WEIGHTS := {"common": 60, "rare": 30, "epic": 10}
const RARITY_COLORS := {
	"common": Color(0.72, 0.70, 0.92),
	"rare": Color(0.55, 0.85, 1.0),
	"epic": Color(1.0, 0.80, 0.42),
}

const BOONS := {
	"bone_splinter": {"name": "Bone Splinter", "desc": "+25% melee damage per stack.", "rarity": "common", "max": 3},
	"grave_hunger": {"name": "Grave Hunger", "desc": "Steal 12% of melee damage as health per stack.", "rarity": "rare", "max": 2},
	"swift_shroud": {"name": "Swift Shroud", "desc": "+12% movement speed per stack.", "rarity": "common", "max": 3},
	"twin_bolt": {"name": "Twin Bolt", "desc": "Your bolt spell fires one extra shard per stack.", "rarity": "rare", "max": 2},
	"legion": {"name": "Legion", "desc": "+1 maximum raised minion per stack.", "rarity": "rare", "max": 2},
	"soul_feast": {"name": "Soul Feast", "desc": "+25% souls from kills per stack.", "rarity": "common", "max": 3},
	"ember_ward": {"name": "Ember Ward", "desc": "Enemies that touch you take 8 damage per stack.", "rarity": "common", "max": 3},
	"vitality": {"name": "Vitality", "desc": "+20 maximum health per stack.", "rarity": "common", "max": 3},
	"runic_mastery": {"name": "Runic Mastery", "desc": "-10% spell cooldowns per stack.", "rarity": "rare", "max": 2},
	"deaths_momentum": {"name": "Death's Momentum", "desc": "-15% blink cooldown per stack.", "rarity": "common", "max": 3},
	"bone_plating": {"name": "Bone Plating", "desc": "-7% damage taken per stack.", "rarity": "common", "max": 3},
	"blood_pact": {"name": "Blood Pact", "desc": "+20% spell damage per stack.", "rarity": "rare", "max": 2},
	"keen_eye": {"name": "Keen Eye", "desc": "+6% critical strike chance per stack.", "rarity": "common", "max": 3},
	"blink_reaver": {"name": "Blink Reaver", "desc": "+50% blink damage per stack.", "rarity": "rare", "max": 2},
	"corpse_tithe": {"name": "Corpse Tithe", "desc": "Every kill restores 3 health per stack.", "rarity": "rare", "max": 2},
	"quickened_hex": {"name": "Quickened Hex", "desc": "-12% melee cooldown per stack.", "rarity": "rare", "max": 2},
	"glass_cannon": {"name": "Glass Cannon", "desc": "+40% damage dealt, but +20% damage taken.", "rarity": "epic", "max": 1},
	"arcane_echo": {"name": "Arcane Echo", "desc": "20% chance a spell cast ignores its cooldown.", "rarity": "epic", "max": 1},
	"grave_tithe": {"name": "Grave Tithe", "desc": "+20% essence banked at the end of a floor per stack.", "rarity": "common", "max": 3},
}

# Bearers (classes): neutral lich plus three specialists picked at run start.
const BEARERS := {
	"lich": {
		"name": "The Lich", "title": "Gravebound",
		"desc": "Balanced in all things. The Ring's first and truest wearer.",
		"hp": 0.0, "attack": 0.0, "move": 1.0, "spell": 1.0,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 1.0,
	},
	"knight": {
		"name": "The Knight", "title": "Oathbroken",
		"desc": "+30 max HP and +4 attack. Takes 15% less damage, moves 8% slower.",
		"hp": 30.0, "attack": 4.0, "move": 0.92, "spell": 1.0,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 0.85,
	},
	"pyromancer": {
		"name": "The Pyromancer", "title": "Cinderblessed",
		"desc": "+30% spell damage and -2 attack. Frail: -15 max HP.",
		"hp": -15.0, "attack": -2.0, "move": 1.0, "spell": 1.3,
		"attack_cd": 1.0, "crit": 0.0, "blink": 1.0, "damage_taken": 1.0,
	},
	"rogue": {
		"name": "The Rogue", "title": "Gravewalker",
		"desc": "-15 max HP. +15% move speed, +12% attack speed, +8% crit, +20% blink damage.",
		"hp": -15.0, "attack": 0.0, "move": 1.15, "spell": 1.0,
		"attack_cd": 0.88, "crit": 0.08, "blink": 1.2, "damage_taken": 1.0,
	},
}

const BEARER_ORDER := ["lich", "knight", "pyromancer", "rogue"]

const SPELLS := {
	"bolt": {
		"bone_bolt": {"name": "Bone Bolt", "desc": "A shard that deals 125% spell damage.", "cd": 1.5, "icon": "res://assets/icon_bolt.png"},
		"scattershot": {"name": "Scattershot", "desc": "Three shards in a spread, 90% damage each.", "cd": 2.2, "icon": "res://assets/icon_scattershot.png"},
		"lance": {"name": "Piercing Lance", "desc": "Fast lance that pierces through enemies, 220%.", "cd": 3.0, "icon": "res://assets/icon_lance.png"},
		"grave_volley": {"name": "Grave Volley", "desc": "Five shards in a wide fan, 65% damage each.", "cd": 2.8, "icon": "res://assets/icon_volley.png"},
	},
	"drain": {
		"life_drain": {"name": "Life Drain", "desc": "Drain nearby enemies and heal 14.", "cd": 5.0, "icon": "res://assets/icon_drain.png"},
		"blood_nova": {"name": "Blood Nova", "desc": "Large blast, heals 25% of damage dealt.", "cd": 7.0, "icon": "res://assets/icon_nova.png"},
		"crimson_siphon": {"name": "Crimson Siphon", "desc": "Drain and heal 10 + 20% of damage dealt.", "cd": 6.0, "icon": "res://assets/icon_siphon.png"},
		"soul_rend": {"name": "Soul Rend", "desc": "Rips the nearest foe for 260%, healing 18%.", "cd": 6.5, "icon": "res://assets/icon_rend.png"},
	},
	"summon": {
		"raise_skeleton": {"name": "Raise Dead", "desc": "Raise one random minion.", "cd": 10.0, "icon": "res://assets/icon_raise.png"},
		"bone_host": {"name": "Bone Host", "desc": "Raise two minions at once.", "cd": 14.0, "icon": "res://assets/icon_host.png"},
		"bone_archer": {"name": "Raise Archer", "desc": "Raise a Bone Archer.", "cd": 8.0, "icon": "res://assets/icon_archer.png"},
		"bone_colossus": {"name": "Grave Colossus", "desc": "Raise a hulking Colossus: 130 HP, 22 damage.", "cd": 12.0, "icon": "res://assets/icon_colossus.png"},
	},
}

const SLOT_KEYS := ["bolt", "drain", "summon"]

var bearer_id: String = "lich"
var pending_start_floor: int = 1
var boons_to_pick: int = 0

var boons: Array[String] = []
var spells: Dictionary = {"bolt": "bone_bolt", "drain": "life_drain", "summon": "raise_skeleton"}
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

func _ready() -> void:
	reset()

func reset() -> void:
	boons.clear()
	boons_to_pick = 0
	spells = {"bolt": "bone_bolt", "drain": "life_drain", "summon": "raise_skeleton"}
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
	_apply_bearer()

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

func set_bearer(id: String) -> bool:
	if not BEARERS.has(id):
		return false
	bearer_id = id
	reset()
	return true

func bearer_name() -> String:
	return str(BEARERS.get(bearer_id, BEARERS["lich"]).get("name", "The Lich"))

func bearer_data() -> Dictionary:
	return BEARERS.get(bearer_id, BEARERS["lich"])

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
	return true

# Weighted, distinct boon picks for the BoonSelect screen.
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

# --- Spells ------------------------------------------------------------------

func spell_id(slot: String) -> String:
	return str(spells.get(slot, ""))

func spell_options(slot: String) -> Dictionary:
	if SPELLS.has(slot):
		return SPELLS[slot]
	return {}

func spell_data(slot: String) -> Dictionary:
	var opts: Dictionary = spell_options(slot)
	var id: String = spell_id(slot)
	if opts.has(id):
		return opts[id]
	return {}

func spell_name(slot: String) -> String:
	return str(spell_data(slot).get("name", slot))

func spell_desc(slot: String, id: String) -> String:
	var opts: Dictionary = spell_options(slot)
	if opts.has(id):
		return str(opts[id].get("desc", ""))
	return ""

func spell_cd(slot: String) -> float:
	return float(spell_data(slot).get("cd", 1.5))

func spell_icon(slot: String) -> String:
	return str(spell_data(slot).get("icon", "res://assets/icon_bolt.png"))

func set_spell(slot: String, id: String) -> bool:
	var opts: Dictionary = spell_options(slot)
	if opts.has(id):
		spells[slot] = id
		return true
	return false
