extends Node

# Persistent meta-progression: essence, capped meta-upgrades, the Ring's resting
# floor (persists across deaths) and the New Game+ cycle counter.

const SAVE_PATH = "user://gravebound_save.json"
const UPGRADE_MAX := 5
const UPGRADE_COUNT := 8
const UPGRADE_STEP := 25
const RING_MAX_FLOOR := 100
const CYCLE_STAT_STEP := 0.25
const CYCLE_ESSENCE_STEP := 0.25

signal essence_changed(value: int)
signal cycle_changed(cycle: int)

var essence: int = 0
var floors_beaten: int = 0
var run_deaths: int = 0
var cycle: int = 1
var ring_floor: int = 1
var echo_skill: String = ""

# Permanent meta-upgrades (each capped at UPGRADE_MAX levels)
var upgrade_levels: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
var max_health_bonus: int = 0
var attack_bonus: int = 0
var spell_damage_bonus: float = 1.0
var minion_health_bonus: float = 1.0
var soul_gain_bonus: float = 1.0
var essence_gain_bonus: float = 1.0
var movement_bonus: float = 0.0
var crit_chance: float = 0.0

var changed: bool = false
var save_path_override: String = ""

func _ready() -> void:
	load_game()

func active_save_path() -> String:
	if save_path_override != "":
		return save_path_override
	return SAVE_PATH

# Redirect all saves to a throw-away file and start from neutral progress so
# automated tests never touch the player's real save.
func begin_test_save() -> void:
	save_path_override = "user://gravebound_test_save.json"
	reset_progress()
	save_game()
	emit_signal("essence_changed", essence)

func load_game() -> void:
	var file = FileAccess.open(active_save_path(), FileAccess.READ)
	if file:
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		if data is Dictionary:
			essence = int(data.get("essence", 0))
			floors_beaten = int(data.get("floors_beaten", 0))
			run_deaths = int(data.get("run_deaths", 0))
			cycle = maxi(1, int(data.get("cycle", 1)))
			ring_floor = clampi(int(data.get("ring_floor", 1)), 1, RING_MAX_FLOOR)
			echo_skill = str(data.get("echo_skill", ""))
			max_health_bonus = int(data.get("max_health_bonus", 0))
			attack_bonus = int(data.get("attack_bonus", 0))
			spell_damage_bonus = float(data.get("spell_damage_bonus", 1.0))
			minion_health_bonus = float(data.get("minion_health_bonus", 1.0))
			soul_gain_bonus = float(data.get("soul_gain_bonus", 1.0))
			essence_gain_bonus = float(data.get("essence_gain_bonus", 1.0))
			movement_bonus = float(data.get("movement_bonus", 0.0))
			crit_chance = float(data.get("crit_chance", 0.0))
			if data.has("upgrade_levels") and data["upgrade_levels"] is Array and data["upgrade_levels"].size() >= UPGRADE_COUNT:
				for i in range(UPGRADE_COUNT):
					upgrade_levels[i] = clampi(int(data["upgrade_levels"][i]), 0, UPGRADE_MAX)
			else:
				upgrade_levels = _derive_levels()
			changed = false

func _derive_levels() -> Array[int]:
	var lv: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
	lv[0] = clampi(max_health_bonus, 0, UPGRADE_MAX)
	lv[1] = clampi(attack_bonus, 0, UPGRADE_MAX)
	lv[2] = clampi(int(round((spell_damage_bonus - 1.0) / 0.25)), 0, UPGRADE_MAX)
	lv[3] = clampi(int(round((minion_health_bonus - 1.0) / 0.25)), 0, UPGRADE_MAX)
	lv[4] = clampi(int(round((soul_gain_bonus - 1.0) / 0.25)), 0, UPGRADE_MAX)
	lv[5] = clampi(int(round((essence_gain_bonus - 1.0) / 0.25)), 0, UPGRADE_MAX)
	lv[6] = clampi(int(round(movement_bonus / 0.15)), 0, UPGRADE_MAX)
	lv[7] = clampi(int(round(crit_chance / 0.10)), 0, UPGRADE_MAX)
	return lv

func save_game() -> void:
	if not changed:
		return
	var data = {
		"essence": essence,
		"floors_beaten": floors_beaten,
		"run_deaths": run_deaths,
		"cycle": cycle,
		"ring_floor": ring_floor,
		"echo_skill": echo_skill,
		"upgrade_levels": upgrade_levels,
		"max_health_bonus": max_health_bonus,
		"attack_bonus": attack_bonus,
		"spell_damage_bonus": spell_damage_bonus,
		"minion_health_bonus": minion_health_bonus,
		"soul_gain_bonus": soul_gain_bonus,
		"essence_gain_bonus": essence_gain_bonus,
		"movement_bonus": movement_bonus,
		"crit_chance": crit_chance,
	}
	var file = FileAccess.open(active_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	changed = false

func add_essence(amount: int) -> void:
	essence += int(round(float(amount) * essence_gain_bonus * cycle_essence_mult()))
	changed = true
	save_game()
	emit_signal("essence_changed", essence)

func spend_essence(amount: int) -> bool:
	if essence >= amount:
		essence -= amount
		changed = true
		save_game()
		emit_signal("essence_changed", essence)
		return true
	return false

# --- Cycle (New Game+) scaling ---------------------------------------------

func cycle_mult() -> float:
	return 1.0 + CYCLE_STAT_STEP * float(maxi(0, cycle - 1))

func cycle_essence_mult() -> float:
	return 1.0 + CYCLE_ESSENCE_STEP * float(maxi(0, cycle - 1))

# --- Upgrades (capped) -------------------------------------------------------

func upgrade_max_level(_index: int) -> int:
	return UPGRADE_MAX

func upgrade_level(index: int) -> int:
	if index >= 0 and index < upgrade_levels.size():
		return upgrade_levels[index]
	return 0

func is_upgrade_maxed(index: int) -> bool:
	return upgrade_level(index) >= upgrade_max_level(index)

func upgrade_current(index: int) -> String:
	match index:
		0:
			return "+%d max HP" % (max_health_bonus * 20)
		1:
			return "+%d attack" % (attack_bonus * 5)
		2:
			return "+%d%% spell damage" % int(round((spell_damage_bonus - 1.0) * 100.0))
		3:
			return "+%d%% minion HP" % int(round((minion_health_bonus - 1.0) * 100.0))
		4:
			return "+%d%% souls" % int(round((soul_gain_bonus - 1.0) * 100.0))
		5:
			return "+%d%% essence" % int(round((essence_gain_bonus - 1.0) * 100.0))
		6:
			return "+%d%% move speed" % int(round(movement_bonus * 100.0))
		7:
			return "+%d%% crit" % int(round(crit_chance * 100.0))
	return ""

func record_floor_beaten() -> void:
	floors_beaten += 1
	changed = true
	save_game()

func record_death() -> void:
	run_deaths += 1
	changed = true
	save_game()

func upgrade_cost(index: int) -> int:
	return 25 + index * 25 + upgrade_level(index) * UPGRADE_STEP

func upgrade_name(index: int) -> String:
	var names := ["Deathless Vigor", "Grave Strength", "Runic Focus", "Bone Legion", "Soul Harvest", "Essence Flow", "Wraith Step", "Death's Edge"]
	if index >= 0 and index < names.size():
		return names[index]
	return "Unknown"

func upgrade_desc(index: int) -> String:
	var descs := ["+20 max HP per level", "+5 attack damage per level", "+25% spell damage per level", "+25% minion HP per level", "+25% souls gained per level", "+25% essence gained per level", "+15% move speed per level", "+10% crit chance per level"]
	if index >= 0 and index < descs.size():
		return descs[index]
	return ""

func can_upgrade(index: int) -> bool:
	if index < 0 or index >= UPGRADE_COUNT:
		return false
	if is_upgrade_maxed(index):
		return false
	return essence >= upgrade_cost(index)

func apply_upgrade(index: int) -> bool:
	if not can_upgrade(index):
		return false
	var cost: int = upgrade_cost(index)
	match index:
		0: max_health_bonus += 1
		1: attack_bonus += 1
		2: spell_damage_bonus += 0.25
		3: minion_health_bonus += 0.25
		4: soul_gain_bonus += 0.25
		5: essence_gain_bonus += 0.25
		6: movement_bonus += 0.15
		7: crit_chance += 0.10
		_: return false
	upgrade_levels[index] += 1
	spend_essence(cost)
	return true

# --- The Ring Remembers -------------------------------------------------------

# When the current bearer dies (or abandons the run) the Ring stays on that
# floor. The next run may begin from the deepest floor the Ring reached.
func remember_ring_floor(floor_reached: int) -> void:
	var clamped: int = clampi(floor_reached, 1, RING_MAX_FLOOR)
	if clamped > ring_floor:
		ring_floor = clamped
		changed = true
		save_game()

# Defeating the final boss: the Ring is cast back down to the first floor and
# the dungeon resets stronger in a new cycle (New Game+).
func complete_cycle() -> void:
	cycle += 1
	ring_floor = 1
	changed = true
	save_game()
	emit_signal("cycle_changed", cycle)

# The Ring remembers the last skill a fallen bearer learned; a later bearer can
# find it again in a Library room (echo skill).
func remember_echo(skill_id: String) -> void:
	if skill_id == "":
		return
	echo_skill = skill_id
	changed = true
	save_game()

# Test helper: zero every persistent value (remember to restore the real save).
func reset_progress() -> void:
	essence = 0
	floors_beaten = 0
	run_deaths = 0
	cycle = 1
	ring_floor = 1
	echo_skill = ""
	upgrade_levels = [0, 0, 0, 0, 0, 0, 0, 0]
	max_health_bonus = 0
	attack_bonus = 0
	spell_damage_bonus = 1.0
	minion_health_bonus = 1.0
	soul_gain_bonus = 1.0
	essence_gain_bonus = 1.0
	movement_bonus = 0.0
	crit_chance = 0.0
	changed = true
