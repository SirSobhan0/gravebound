extends Node

const ROOM_W := 480.0
const ROOM_H := 360.0

# One hundred floors, five acts of twenty.
const FLOOR_COUNT := 100
const ACT_COUNT := 5
const ACT_NAMES := ["The Shallows", "The Ossuary", "The Choir", "The Abyss", "The Endless Crypt"]

# Floor omens: a random dungeon curse/gift applied for the whole floor.
const OMENS := {
	"none": {"name": "Still Air", "desc": "The dungeon holds its breath.", "color": Color(0.75, 0.75, 0.85)},
	"blood_moon": {"name": "Blood Moon", "desc": "Enemies move 20% faster and hit 20% harder.", "enemy_speed": 1.2, "enemy_dmg": 1.2, "color": Color(1.0, 0.45, 0.4)},
	"iron_hide": {"name": "Iron Hide", "desc": "Enemies have 30% more health.", "enemy_hp": 1.3, "color": Color(0.7, 0.75, 1.0)},
	"soul_tide": {"name": "Soul Tide", "desc": "+50% souls from kills.", "souls": 1.5, "color": Color(0.5, 0.95, 1.0)},
	"silence": {"name": "Silence", "desc": "Skill cooldowns are 25% longer.", "cd": 1.25, "color": Color(0.65, 0.6, 0.85)},
	"frenzy": {"name": "Frenzy", "desc": "You attack 15% faster, but enemies hit 15% harder.", "player_cd": 0.85, "enemy_dmg": 1.15, "color": Color(1.0, 0.85, 0.4)},
	"grave_wind": {"name": "Grave Wind", "desc": "+50% Ring experience.", "xp": 1.5, "color": Color(0.7, 1.0, 0.7)},
}

const OMEN_KEYS := ["blood_moon", "iron_hide", "soul_tide", "silence", "frenzy", "grave_wind"]

var next_floor_index: int = 1
var next_floor_data: Dictionary = {}

func floor_grid(floor_index: int) -> Vector2i:
	var f: int = clampi(floor_index, 1, FLOOR_COUNT)
	match f:
		1:
			return Vector2i(4, 3)
		2:
			return Vector2i(5, 3)
		3:
			return Vector2i(5, 4)
		4:
			return Vector2i(6, 4)
		5:
			return Vector2i(6, 5)
	var w: int = clampi(6 + int((f - 5) / 20), 6, 9)
	var h: int = clampi(5 + int((f - 5) / 33), 5, 7)
	return Vector2i(w, h)

func floor_act(floor_index: int) -> int:
	return clampi(1 + int((clampi(floor_index, 1, FLOOR_COUNT) - 1) / 20), 1, ACT_COUNT)

func act_name(floor_index: int) -> String:
	return str(ACT_NAMES[floor_act(floor_index) - 1])

func _opposite(dir: String) -> String:
	if dir == "n":
		return "s"
	if dir == "s":
		return "n"
	if dir == "e":
		return "w"
	return "e"

func roll_omen(floor_index: int, rng: RandomNumberGenerator) -> String:
	if floor_index <= 1 and rng.randf() > 0.3:
		return "none"
	var key: String = str(OMEN_KEYS[rng.randi_range(0, OMEN_KEYS.size() - 1)])
	return key

func omen_data(id: String) -> Dictionary:
	if OMENS.has(id):
		return OMENS[id]
	return OMENS["none"]

# Seeded maze: randomized DFS spanning tree + a few loops. Boss sits at the
# farthest room from the start so every maze has multiple routes to choose from.
func generate_floor(floor_index: int, seed_value: int) -> Dictionary:
	floor_index = clampi(floor_index, 1, FLOOR_COUNT)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + floor_index * 131
	var grid: Vector2i = floor_grid(floor_index)
	var w: int = grid.x
	var h: int = grid.y
	var total: int = w * h
	var carved: Array = []
	for i in range(total):
		carved.append({})
	var seen: Array = []
	for i in range(total):
		seen.append(false)
	var start_y: int = int(h / 2.0)
	var start_idx: int = start_y * w
	var stack: Array[int] = [start_idx]
	seen[start_idx] = true
	var dirs := ["n", "e", "s", "w"]
	while not stack.is_empty():
		var cur: int = stack[stack.size() - 1]
		var cx: int = cur % w
		var cy: int = int(cur / w)
		var options: Array = []
		for d in dirs:
			var nx: int = cx
			var ny: int = cy
			if d == "n":
				ny -= 1
			elif d == "s":
				ny += 1
			elif d == "e":
				nx += 1
			else:
				nx -= 1
			if nx >= 0 and nx < w and ny >= 0 and ny < h and not seen[ny * w + nx]:
				options.append([d, ny * w + nx])
		if options.is_empty():
			stack.pop_back()
			continue
		var pick: Array = options[rng.randi_range(0, options.size() - 1)]
		var nd: String = str(pick[0])
		var ni: int = int(pick[1])
		carved[cur][nd] = true
		carved[ni][_opposite(nd)] = true
		seen[ni] = true
		stack.append(ni)
	# extra loops so routes branch
	for y in range(h):
		for x in range(w):
			if x + 1 < w and rng.randf() < 0.2:
				var a: int = y * w + x
				var b: int = a + 1
				if not carved[a].has("e"):
					carved[a]["e"] = true
					carved[b]["w"] = true
			if y + 1 < h and rng.randf() < 0.2:
				var a2: int = y * w + x
				var b2: int = a2 + w
				if not carved[a2].has("s"):
					carved[a2]["s"] = true
					carved[b2]["n"] = true
	# BFS distances from start
	var dist: Array = []
	for i in range(total):
		dist.append(-1)
	dist[start_idx] = 0
	var queue: Array[int] = [start_idx]
	var head := 0
	while head < queue.size():
		var cur2: int = queue[head]
		head += 1
		var cx2: int = cur2 % w
		var cy2: int = int(cur2 / w)
		var keys: Array = carved[cur2].keys()
		for d2 in keys:
			var nx2: int = cx2
			var ny2: int = cy2
			if d2 == "n":
				ny2 -= 1
			elif d2 == "s":
				ny2 += 1
			elif d2 == "e":
				nx2 += 1
			else:
				nx2 -= 1
			var ni2: int = ny2 * w + nx2
			if dist[ni2] == -1:
				dist[ni2] = int(dist[cur2]) + 1
				queue.append(ni2)
	# boss is a farthest room
	var boss_idx: int = start_idx
	var boss_dist: int = 0
	for i in range(total):
		if int(dist[i]) > boss_dist:
			boss_dist = int(dist[i])
			boss_idx = i
	var omen: String = roll_omen(floor_index, rng)
	# build room records
	var rooms: Array[Dictionary] = []
	for y in range(h):
		for x in range(w):
			var idx: int = y * w + x
			var rtype: String = "combat"
			if idx == start_idx:
				rtype = "start"
			elif idx == boss_idx:
				rtype = "boss"
			elif int(dist[idx]) >= 2 and rng.randf() < 0.36:
				var roll: float = rng.randf()
				if roll < 0.28:
					rtype = "elite"
				elif roll < 0.48:
					rtype = "shrine"
				elif roll < 0.66:
					rtype = "treasure"
				elif roll < 0.80:
					rtype = "altar"
				elif roll < 0.92:
					rtype = "library"
				else:
					rtype = "cursed"
			var enemy_count: int = 0
			if rtype == "combat":
				enemy_count = rng.randi_range(1, mini(2 + int(floor_index / 6), 7))
			elif rtype == "elite":
				enemy_count = rng.randi_range(0, 1 + int(floor_index / 30))
			elif rtype == "cursed":
				enemy_count = rng.randi_range(2, 2 + mini(1 + int(floor_index / 25), 4))
			var nb := {"n": -1, "e": -1, "s": -1, "w": -1}
			var ckeys: Array = carved[idx].keys()
			for d3 in ckeys:
				var nx3: int = x
				var ny3: int = y
				if d3 == "n":
					ny3 -= 1
				elif d3 == "s":
					ny3 += 1
				elif d3 == "e":
					nx3 += 1
				else:
					nx3 -= 1
				nb[d3] = ny3 * w + nx3
			rooms.append({
				"index": idx,
				"gx": x,
				"gy": y,
				"type": rtype,
				"is_boss": idx == boss_idx,
				"is_start": idx == start_idx,
				"enemy_count": enemy_count,
				"enemy_theme": rng.randi_range(0, 3),
				"neighbors": nb,
				"distance": int(dist[idx]),
			})
	return {
		"width": w,
		"height": h,
		"start": start_idx,
		"boss": boss_idx,
		"rooms": rooms,
		"seed": int(rng.seed),
		"floor": floor_index,
		"act": floor_act(floor_index),
		"act_name": act_name(floor_index),
		"omen": omen,
	}

func enemy_names() -> Array[String]:
	return [
		"Hollow Husk", "Ash Shambler", "Grave Warden",
		"Bone Stalker", "Soul Leech", "Crypt Reaver",
		"Cinder Bomber", "Choir Acolyte", "Grave Splitter",
		"Mirror Wraith", "Bone Summoner", "Iron Juggernaut",
		"Censer Wraith", "Bone Ballista", "Cinder Thrall",
	]

func enemy_for_theme(theme: int, floor_index: int) -> String:
	var types: Array[String] = enemy_names()
	var idx: int = (theme * 2 + (floor_index % 3)) % types.size()
	return types[idx]

func enemy_stats(enemy_name: String, floor_index: int) -> Dictionary:
	var base := {
		"Hollow Husk": {"hp": 24.0, "dmg": 8.0, "speed": 110.0, "color": Color(0.85, 0.45, 0.45)},
		"Ash Shambler": {"hp": 32.0, "dmg": 10.0, "speed": 90.0, "color": Color(0.75, 0.55, 0.35)},
		"Grave Warden": {"hp": 44.0, "dmg": 12.0, "speed": 75.0, "color": Color(0.55, 0.5, 0.7)},
		"Bone Stalker": {"hp": 26.0, "dmg": 11.0, "speed": 150.0, "color": Color(0.9, 0.85, 0.7)},
		"Soul Leech": {"hp": 30.0, "dmg": 9.0, "speed": 100.0, "color": Color(0.5, 0.85, 0.85)},
		"Crypt Reaver": {"hp": 38.0, "dmg": 14.0, "speed": 120.0, "color": Color(0.7, 0.3, 0.5)},
		"Cinder Bomber": {"hp": 22.0, "dmg": 12.0, "speed": 135.0, "color": Color(1.0, 0.55, 0.25)},
		"Choir Acolyte": {"hp": 34.0, "dmg": 6.0, "speed": 95.0, "color": Color(0.45, 0.9, 0.85)},
		"Grave Splitter": {"hp": 42.0, "dmg": 10.0, "speed": 105.0, "color": Color(0.6, 0.95, 0.55)},
		"Mirror Wraith": {"hp": 30.0, "dmg": 10.0, "speed": 120.0, "color": Color(0.7, 0.8, 1.0)},
		"Bone Summoner": {"hp": 38.0, "dmg": 7.0, "speed": 85.0, "color": Color(0.85, 0.8, 0.6)},
		"Iron Juggernaut": {"hp": 90.0, "dmg": 16.0, "speed": 55.0, "color": Color(0.6, 0.65, 0.8)},
		"Censer Wraith": {"hp": 40.0, "dmg": 8.0, "speed": 95.0, "color": Color(0.55, 0.9, 0.6)},
		"Bone Ballista": {"hp": 46.0, "dmg": 19.0, "speed": 42.0, "color": Color(0.85, 0.8, 0.68)},
		"Cinder Thrall": {"hp": 13.0, "dmg": 7.0, "speed": 190.0, "color": Color(1.0, 0.45, 0.35)},
	}
	var stats: Dictionary = base.get(enemy_name, base["Hollow Husk"]).duplicate()
	var mult: float = (1.0 + 0.10 * float(floor_index - 1)) * SaveManager.cycle_mult()
	stats["hp"] = float(stats["hp"]) * mult
	stats["dmg"] = float(stats["dmg"]) * mult
	return stats

func enemy_kind(enemy_name: String) -> String:
	match enemy_name:
		"Ash Shambler":
			return "ranged"
		"Grave Warden":
			return "tank"
		"Bone Stalker":
			return "charger"
		"Soul Leech":
			return "orbiter"
		"Crypt Reaver":
			return "reaver"
		"Cinder Bomber":
			return "bomber"
		"Choir Acolyte":
			return "healer"
		"Grave Splitter":
			return "splitter"
		"Mirror Wraith":
			return "mirror"
		"Bone Summoner":
			return "summoner"
		"Iron Juggernaut":
			return "juggernaut"
		"Censer Wraith":
			return "censer"
		"Bone Ballista":
			return "ballista"
		"Cinder Thrall":
			return "thrall"
		_:
			return "melee"

func enemy_sprite(enemy_name: String) -> String:
	match enemy_name:
		"Ash Shambler":
			return "res://assets/enemy_shambler.png"
		"Grave Warden":
			return "res://assets/enemy_warden.png"
		"Bone Stalker":
			return "res://assets/enemy_stalker.png"
		"Soul Leech":
			return "res://assets/enemy_leech.png"
		"Crypt Reaver":
			return "res://assets/enemy_reaver.png"
		"Cinder Bomber":
			return "res://assets/enemy_bomber.png"
		"Choir Acolyte":
			return "res://assets/enemy_acolyte.png"
		"Grave Splitter":
			return "res://assets/enemy_splitter.png"
		"Mirror Wraith":
			return "res://assets/enemy_mirror.png"
		"Bone Summoner":
			return "res://assets/enemy_summoner.png"
		"Iron Juggernaut":
			return "res://assets/enemy_juggernaut.png"
		"Censer Wraith":
			return "res://assets/enemy_censer.png"
		"Bone Ballista":
			return "res://assets/enemy_ballista.png"
		"Cinder Thrall":
			return "res://assets/enemy_thrall.png"
		_:
			return "res://assets/enemy_husk.png"

func minion_types() -> Array[String]:
	return ["Skeleton", "Bone Archer"]

func boss_kind(floor_index: int) -> String:
	var f: int = clampi(floor_index, 1, FLOOR_COUNT)
	match ((f - 1) % 7):
		0:
			return "warden"
		1:
			return "sovereign"
		2:
			return "regent"
		3:
			return "choir"
		4:
			return "devourer"
		5:
			return "tyrant"
	return "widow"

func boss_display_name(kind: String) -> String:
	match kind:
		"regent":
			return "The Dread Regent"
		"sovereign":
			return "The Crypt Sovereign"
		"choir":
			return "The Silent Choir"
		"devourer":
			return "The Grave Devourer"
		"tyrant":
			return "The Bone Tyrant"
		"widow":
			return "The Ashen Widow"
		_:
			return "Ossuary Warden"

func boss_sprite(kind: String) -> String:
	match kind:
		"regent":
			return "res://assets/boss_regent.png"
		"sovereign":
			return "res://assets/boss_sovereign.png"
		"choir":
			return "res://assets/boss_choir.png"
		"devourer":
			return "res://assets/boss_devourer.png"
		"tyrant":
			return "res://assets/boss_tyrant.png"
		"widow":
			return "res://assets/boss_widow.png"
		_:
			return "res://assets/boss_warden.png"
