extends Node2D

signal exit_entered(dir_name: String)

const ROOM_W := 480.0
const ROOM_H := 360.0
const WALL := 24.0
const DOOR_ZONE := 58.0
const EDGE_SPAN := 84.0
const ROOM_TINTS: Array[Color] = [Color(1.0, 1.0, 1.0), Color(0.84, 1.0, 1.0), Color(1.0, 0.84, 0.88), Color(0.82, 1.0, 0.86), Color(1.0, 0.8, 0.72)]
const ELITE_AFFIXES := ["frenzied", "warded", "volatile"]

var room_data: Dictionary = {}
var floor_index: int = 1
var enemies: Array[Node] = []
var door_open: bool = false
var door_sprites: Dictionary = {}
var portal_sprite: Sprite2D = null
var torches: Array = []
var time: float = 0.0
var exited_dirs: Dictionary = {}
var entry_grace: float = 0.0
var interaction_done: bool = false
var interaction_needed: bool = false
var shrine_sprite: Sprite2D = null
var shrine_glow: Sprite2D = null
var chest_sprite: Sprite2D = null
var spikes: Array = []
var loot_given: bool = false
var rng: RandomNumberGenerator

func setup(data: Dictionary, f_index: int) -> void:
	room_data = data
	floor_index = f_index
	rng = RandomNumberGenerator.new()
	rng.seed = int(data.get("index", 0)) * 911 + f_index * 53
	_build_background()
	_build_walls()
	_build_decor()
	_build_doors()
	var room_type: String = str(data.get("type", "combat"))
	if room_type == "boss" or data.get("is_boss", false):
		_build_portal()
		_spawn_boss()
	elif room_type == "elite":
		_spawn_elite()
	elif room_type == "shrine":
		interaction_needed = true
		_build_shrine()
	elif room_type == "treasure":
		interaction_needed = true
		_build_chest()
		if f_index >= 2:
			_build_spikes([Vector2(160.0, 140.0), Vector2(320.0, 224.0)])
	elif room_type == "start":
		pass
	elif room_type == "altar":
		interaction_needed = true
		_build_altar()
	elif room_type == "library":
		interaction_needed = true
		_build_library()
	elif room_type == "cursed":
		interaction_needed = true
		_build_cursed_chest()
	else:
		_spawn_enemies()
		if f_index >= 2 and rng.randf() < 0.4:
			_build_spikes([Vector2(rng.randf_range(150.0, 330.0), rng.randf_range(110.0, 250.0))])

func on_enter(_entry_dir: String) -> void:
	entry_grace = 0.35
	exited_dirs.clear()

func _build_background() -> void:
	var bg := Sprite2D.new()
	var variant: int = (int(room_data.get("gx", 0)) + int(room_data.get("gy", 0)) * 2 + floor_index) % 5
	var path := "res://assets/room_bg_%d.png" % variant
	if not ResourceLoader.exists(path):
		path = "res://assets/room_bg_0.png"
	bg.texture = load(path)
	bg.centered = false
	bg.z_index = -10
	bg.modulate = ROOM_TINTS[(floor_index - 1) % ROOM_TINTS.size()]
	add_child(bg)

func _build_walls() -> void:
	_wall(Vector2(ROOM_W / 2.0, WALL / 2.0), Vector2(ROOM_W, WALL))
	_wall(Vector2(ROOM_W / 2.0, ROOM_H - WALL / 2.0), Vector2(ROOM_W, WALL))
	_wall(Vector2(WALL / 2.0, ROOM_H / 2.0), Vector2(WALL, ROOM_H))
	_wall(Vector2(ROOM_W - WALL / 2.0, ROOM_H / 2.0), Vector2(WALL, ROOM_H))

func _wall(center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 8
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = center
	body.add_child(shape)
	add_child(body)

func _build_decor() -> void:
	for tx in [84.0, 240.0, 396.0]:
		var torch := Sprite2D.new()
		torch.texture = load("res://assets/torch.png")
		torch.position = Vector2(tx, 24.0)
		torch.z_index = 2
		add_child(torch)
		var glow := Sprite2D.new()
		glow.texture = load("res://assets/glow.png")
		glow.position = Vector2(tx, 22.0)
		glow.scale = Vector2(2.6, 2.6)
		var tint := Color(1.0, 0.75, 0.45, 0.55)
		if floor_index == 2:
			tint = Color(0.45, 0.9, 1.0, 0.5)
		elif floor_index == 3:
			tint = Color(1.0, 0.45, 0.55, 0.55)
		elif floor_index == 4:
			tint = Color(0.55, 1.0, 0.65, 0.5)
		elif floor_index >= 5:
			tint = Color(1.0, 0.6, 0.35, 0.6)
		glow.modulate = tint
		glow.z_index = -2
		add_child(glow)
		torches.append(torch)
		torches.append(glow)
	for px in [72.0, 408.0]:
		for py in [96.0, 264.0]:
			var pillar := Sprite2D.new()
			pillar.texture = load("res://assets/pillar.png")
			pillar.position = Vector2(px, py)
			pillar.z_index = 1
			add_child(pillar)
	for i in range(2):
		var ts := Sprite2D.new()
		ts.texture = load("res://assets/tombstone.png")
		ts.position = Vector2(rng.randf_range(120.0, 360.0), rng.randf_range(86.0, 274.0))
		ts.z_index = 1
		ts.modulate = Color(0.82, 0.82, 0.94, 0.95)
		add_child(ts)

func _build_doors() -> void:
	var nb: Dictionary = room_data.get("neighbors", {})
	for dir in ["n", "e", "s", "w"]:
		if not nb.has(dir) or int(nb[dir]) < 0:
			continue
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/door_closed.png")
		sprite.z_index = 3
		if dir == "n":
			sprite.position = Vector2(ROOM_W / 2.0, WALL)
			sprite.rotation = PI / 2.0
		elif dir == "s":
			sprite.position = Vector2(ROOM_W / 2.0, ROOM_H - WALL)
			sprite.rotation = PI / 2.0
		elif dir == "e":
			sprite.position = Vector2(ROOM_W - WALL, ROOM_H / 2.0)
		else:
			sprite.position = Vector2(WALL, ROOM_H / 2.0)
		add_child(sprite)
		door_sprites[dir] = sprite

func _build_portal() -> void:
	portal_sprite = Sprite2D.new()
	portal_sprite.texture = load("res://assets/door_open.png")
	portal_sprite.position = Vector2(ROOM_W / 2.0, ROOM_H / 2.0)
	portal_sprite.scale = Vector2(1.6, 1.6)
	portal_sprite.modulate = Color(0.8, 0.5, 1.0, 1.0)
	portal_sprite.z_index = 2
	portal_sprite.visible = false
	add_child(portal_sprite)

func _open_doors() -> void:
	door_open = true
	for dir in door_sprites.keys():
		var sprite = door_sprites[dir]
		if is_instance_valid(sprite):
			sprite.texture = load("res://assets/door_open.png")
	if portal_sprite != null:
		portal_sprite.visible = true
	_maybe_elite_loot()
	Sfx.play("door", 1.0, -6.0)

func _maybe_elite_loot() -> void:
	if loot_given:
		return
	loot_given = true
	if str(room_data.get("type", "")) == "elite" and rng.randf() < 0.4:
		var relic_id: String = RunState.roll_relic_choice()
		if relic_id != "":
			RunState.add_relic(relic_id)

func _grant_item() -> void:
	var item_id: String = RunState.roll_item_choice()
	RunState.add_item(item_id)

func _spawn_enemies() -> void:
	var count: int = int(room_data.get("enemy_count", 0))
	var theme: int = int(room_data.get("enemy_theme", 0))
	var hp_m: float = RunState.omen_mult("enemy_hp")
	var dmg_m: float = RunState.omen_mult("enemy_dmg")
	var spd_m: float = RunState.omen_mult("enemy_speed")
	for i in range(count):
		var enemy_name := RoomGenerator.enemy_for_theme(theme + i, floor_index)
		var stats: Dictionary = RoomGenerator.enemy_stats(enemy_name, floor_index)
		var enemy = load("res://scenes/Enemy.tscn").instantiate()
		enemy.position = Vector2(rng.randf_range(110.0, ROOM_W - 90.0), rng.randf_range(84.0, ROOM_H - 84.0))
		add_child(enemy)
		enemy.setup(float(stats["hp"]) * hp_m, float(stats["dmg"]) * dmg_m, float(stats["speed"]) * spd_m, stats["color"], enemy_name, false, _affix_for(elite_affix_roll()))
		enemies.append(enemy)

func _affix_for(roll: String) -> String:
	if floor_index < 2:
		return ""
	return roll

func elite_affix_roll() -> String:
	if rng.randf() < 0.35:
		return ""
	return str(ELITE_AFFIXES[rng.randi_range(0, ELITE_AFFIXES.size() - 1)])

func _spawn_elite() -> void:
	var theme: int = int(room_data.get("enemy_theme", 0))
	var elite_name := RoomGenerator.enemy_for_theme(theme, floor_index)
	var stats: Dictionary = RoomGenerator.enemy_stats(elite_name, floor_index)
	var hp_m: float = RunState.omen_mult("enemy_hp")
	var dmg_m: float = RunState.omen_mult("enemy_dmg")
	var spd_m: float = RunState.omen_mult("enemy_speed")
	var boss = load("res://scenes/Enemy.tscn").instantiate()
	boss.position = Vector2(ROOM_W * 0.6, ROOM_H * 0.5)
	add_child(boss)
	boss.setup(float(stats["hp"]) * hp_m, float(stats["dmg"]) * dmg_m, float(stats["speed"]) * spd_m, stats["color"], elite_name, true, elite_affix_roll())
	enemies.append(boss)
	var extra: int = int(room_data.get("enemy_count", 0))
	for i in range(extra):
		var minion_name := RoomGenerator.enemy_for_theme(theme + 1, floor_index)
		var mstats: Dictionary = RoomGenerator.enemy_stats(minion_name, floor_index)
		var enemy = load("res://scenes/Enemy.tscn").instantiate()
		enemy.position = Vector2(rng.randf_range(110.0, ROOM_W - 90.0), rng.randf_range(84.0, ROOM_H - 84.0))
		add_child(enemy)
		enemy.setup(float(mstats["hp"]) * hp_m, float(mstats["dmg"]) * dmg_m, float(mstats["speed"]) * spd_m, mstats["color"], minion_name)
		enemies.append(enemy)

func _spawn_boss() -> void:
	var boss = load("res://scenes/Boss.tscn").instantiate()
	boss.position = Vector2(ROOM_W * 0.65, ROOM_H * 0.5)
	add_child(boss)
	var cm: float = SaveManager.cycle_mult()
	var hp_m: float = RunState.omen_mult("enemy_hp")
	var dmg_m: float = RunState.omen_mult("enemy_dmg")
	boss.setup((300.0 + 150.0 * float(floor_index)) * cm * hp_m, (16.0 + 4.0 * float(floor_index)) * cm * dmg_m, 70.0, RoomGenerator.boss_kind(floor_index))
	enemies.append(boss)

func _build_shrine() -> void:
	var pos := Vector2(ROOM_W / 2.0, ROOM_H / 2.0 - 16.0)
	var glow := Sprite2D.new()
	glow.texture = load("res://assets/glow.png")
	glow.position = pos + Vector2(0.0, -26.0)
	glow.scale = Vector2(2.4, 2.4)
	glow.modulate = Color(0.5, 1.0, 0.6, 0.5)
	glow.z_index = 1
	add_child(glow)
	var shrine := Sprite2D.new()
	shrine.texture = load("res://assets/shrine.png")
	shrine.position = pos
	shrine.z_index = 2
	add_child(shrine)
	shrine_sprite = shrine
	shrine_glow = glow
	var area := _interact_area(pos, 56.0)
	area.body_entered.connect(_on_shrine_touch)

func _on_shrine_touch(body: Node) -> void:
	if interaction_done or not body.is_in_group("player"):
		return
	interaction_done = true
	body.heal(body.max_health_value() * 0.35)
	if shrine_sprite:
		shrine_sprite.modulate = Color(0.55, 0.62, 0.58, 1.0)
	if shrine_glow and is_instance_valid(shrine_glow):
		shrine_glow.visible = false
	var host = get_tree().current_scene
	if host and shrine_sprite:
		Fx.burst(host, global_position + shrine_sprite.position, Color(0.55, 1.0, 0.65), 16, 150.0)
	Sfx.play("pickup", 0.9, -2.0)

func _build_chest() -> void:
	var pos := Vector2(ROOM_W / 2.0, ROOM_H / 2.0 - 10.0)
	var chest := Sprite2D.new()
	chest.texture = load("res://assets/chest.png")
	chest.position = pos
	chest.z_index = 2
	add_child(chest)
	chest_sprite = chest
	var area := _interact_area(pos, 50.0)
	area.body_entered.connect(_on_chest_touch)

func _on_chest_touch(body: Node) -> void:
	if interaction_done or not body.is_in_group("player"):
		return
	interaction_done = true
	Combat.add_souls(40)
	UIManager.add_souls(40)
	body.heal(10.0)
	_grant_item()
	if rng.randf() < 0.2:
		RunState.add_relic(RunState.roll_relic_choice())
	if chest_sprite:
		chest_sprite.modulate = Color(0.55, 0.5, 0.45, 1.0)
	var host = get_tree().current_scene
	if host and chest_sprite:
		Fx.burst(host, global_position + chest_sprite.position, Color(1.0, 0.85, 0.4), 16, 150.0)
	Sfx.play("pickup", 0.8, -2.0)

func _build_altar() -> void:
	var pos := Vector2(ROOM_W / 2.0, ROOM_H / 2.0 - 16.0)
	var glow := Sprite2D.new()
	glow.texture = load("res://assets/glow.png")
	glow.position = pos + Vector2(0.0, -26.0)
	glow.scale = Vector2(2.6, 2.6)
	glow.modulate = Color(1.0, 0.3, 0.35, 0.5)
	glow.z_index = 1
	add_child(glow)
	var altar := Sprite2D.new()
	altar.texture = load("res://assets/shrine.png")
	altar.position = pos
	altar.modulate = Color(0.85, 0.42, 0.48, 1.0)
	altar.z_index = 2
	add_child(altar)
	shrine_sprite = altar
	shrine_glow = glow
	var area := _interact_area(pos, 56.0)
	area.body_entered.connect(_on_altar_touch)

func _on_altar_touch(body: Node) -> void:
	if interaction_done or not body.is_in_group("player"):
		return
	var cost: float = maxf(8.0, body.max_health_value() * 0.18)
	if body.health <= cost + 6.0:
		Sfx.play("ui", 0.7, -8.0)
		return
	interaction_done = true
	body.health = maxf(1.0, body.health - cost)
	UIManager.set_health(body.health, body.max_health_value())
	RunState.pending_boon_picks += 1
	if shrine_sprite:
		shrine_sprite.modulate = Color(0.5, 0.32, 0.34, 1.0)
	if shrine_glow and is_instance_valid(shrine_glow):
		shrine_glow.visible = false
	var host = get_tree().current_scene
	if host and shrine_sprite:
		Fx.burst(host, global_position + shrine_sprite.position, Color(1.0, 0.3, 0.35), 18, 150.0)
		Fx.spawn_damage(host, global_position + shrine_sprite.position + Vector2(0.0, -40.0), cost, false, Color(1.0, 0.45, 0.45))
	Sfx.play("drain", 0.9, -2.0)

func _build_library() -> void:
	var pos := Vector2(ROOM_W / 2.0, ROOM_H / 2.0 - 16.0)
	var glow := Sprite2D.new()
	glow.texture = load("res://assets/glow.png")
	glow.position = pos + Vector2(0.0, -22.0)
	glow.scale = Vector2(2.6, 2.6)
	glow.modulate = Color(0.5, 0.75, 1.0, 0.5)
	glow.z_index = 1
	add_child(glow)
	var shelf := Sprite2D.new()
	shelf.texture = load("res://assets/tombstone.png")
	shelf.position = pos
	shelf.scale = Vector2(1.8, 1.8)
	shelf.modulate = Color(0.65, 0.85, 1.0, 1.0)
	shelf.z_index = 2
	add_child(shelf)
	shrine_sprite = shelf
	shrine_glow = glow
	var area := _interact_area(pos, 58.0)
	area.body_entered.connect(_on_library_touch)

func _on_library_touch(body: Node) -> void:
	if interaction_done or not body.is_in_group("player"):
		return
	interaction_done = true
	if RunState.skills.size() < RunState.skill_slot_count():
		RunState.pending_skill_picks += 1
		var echo: String = SaveManager.echo_skill
		if echo != "" and not RunState.knows_skill(echo) and RunState.SKILLS.has(echo):
			RunState.forced_skill_choice = echo
		if shrine_sprite:
			shrine_sprite.modulate = Color(0.7, 0.75, 0.9, 1.0)
	else:
		Combat.add_souls(30)
		UIManager.add_souls(30)
		body.heal(8.0)
		if shrine_sprite:
			shrine_sprite.modulate = Color(0.6, 0.55, 0.6, 1.0)
	if shrine_glow and is_instance_valid(shrine_glow):
		shrine_glow.visible = false
	var host = get_tree().current_scene
	if host and shrine_sprite:
		Fx.burst(host, global_position + shrine_sprite.position, Color(0.55, 0.8, 1.0), 16, 150.0)
	Sfx.play("pickup", 0.9, -2.0)

func _build_cursed_chest() -> void:
	var pos := Vector2(ROOM_W / 2.0, ROOM_H / 2.0 - 10.0)
	var glow := Sprite2D.new()
	glow.texture = load("res://assets/glow.png")
	glow.position = pos + Vector2(0.0, -14.0)
	glow.scale = Vector2(2.2, 2.2)
	glow.modulate = Color(1.0, 0.4, 0.3, 0.30)
	glow.z_index = 1
	add_child(glow)
	var chest := Sprite2D.new()
	chest.texture = load("res://assets/chest.png")
	chest.position = pos
	chest.modulate = Color(0.95, 0.62, 0.6, 1.0)
	chest.z_index = 2
	add_child(chest)
	chest_sprite = chest
	var area := _interact_area(pos, 52.0)
	area.body_entered.connect(_on_cursed_touch)

func _on_cursed_touch(body: Node) -> void:
	if interaction_done or not body.is_in_group("player"):
		return
	interaction_done = true
	Combat.add_souls(25)
	UIManager.add_souls(25)
	_grant_item()
	if rng.randf() < 0.3:
		RunState.add_relic(RunState.roll_relic_choice())
	if chest_sprite:
		chest_sprite.modulate = Color(0.45, 0.3, 0.3, 1.0)
	var host = get_tree().current_scene
	if host and chest_sprite:
		Fx.burst(host, global_position + chest_sprite.position, Color(1.0, 0.35, 0.25), 20, 170.0)
	Sfx.play("hurt", 0.8, -4.0)
	_spawn_enemies()

func _build_spikes(points: Array) -> void:
	for i in range(points.size()):
		var s := Sprite2D.new()
		s.texture = load("res://assets/trap.png")
		s.position = points[i]
		s.z_index = 2
		add_child(s)
		spikes.append({"sprite": s, "pos": points[i], "phase": float(i) * 0.9, "hit_cd": 0.0})

func _process_spikes(delta: float) -> void:
	if spikes.is_empty():
		return
	var p = _find_player()
	for sp in spikes:
		sp["hit_cd"] = maxf(0.0, float(sp["hit_cd"]) - delta)
		var cycle: float = fmod(time + float(sp["phase"]), 2.0)
		var active: bool = cycle < 0.85
		var sprite = sp["sprite"]
		if is_instance_valid(sprite):
			sprite.modulate = Color(1.0, 0.85, 0.85, 1.0) if active else Color(0.5, 0.5, 0.62, 0.8)
		if active and p != null and float(sp["hit_cd"]) <= 0.0:
			if p.global_position.distance_to(global_position + Vector2(sp["pos"])) < 26.0:
				p.take_damage(12.0, "enemy")
				sp["hit_cd"] = 0.5

func _interact_area(pos: Vector2, radius: float) -> Area2D:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	area.add_child(shape)
	area.position = pos
	add_child(area)
	return area

func _process(delta: float) -> void:
	time += delta
	entry_grace = maxf(0.0, entry_grace - delta)
	for i in range(torches.size()):
		var node = torches[i]
		if not is_instance_valid(node):
			continue
		var flick: float = 0.85 + 0.15 * sin(time * 9.0 + float(i) * 1.7)
		if i % 2 == 0:
			node.scale = Vector2(1.0, flick)
		else:
			node.modulate.a = 0.45 + 0.15 * flick
	_process_spikes(delta)
	if not door_open and _alive_enemies() == 0 and (not interaction_needed or interaction_done):
		_open_doors()
	if door_open and entry_grace <= 0.0:
		var p = _find_player()
		if p != null:
			_check_exit(p)

func _check_exit(p: Node) -> void:
	var local: Vector2 = p.global_position - global_position
	var nb: Dictionary = room_data.get("neighbors", {})
	if nb.get("e", -1) >= 0 and local.x > ROOM_W - DOOR_ZONE and absf(local.y - ROOM_H / 2.0) < EDGE_SPAN:
		_try_exit("e")
	elif nb.get("w", -1) >= 0 and local.x < DOOR_ZONE and absf(local.y - ROOM_H / 2.0) < EDGE_SPAN:
		_try_exit("w")
	elif nb.get("n", -1) >= 0 and local.y < DOOR_ZONE and absf(local.x - ROOM_W / 2.0) < EDGE_SPAN:
		_try_exit("n")
	elif nb.get("s", -1) >= 0 and local.y > ROOM_H - DOOR_ZONE and absf(local.x - ROOM_W / 2.0) < EDGE_SPAN:
		_try_exit("s")
	elif bool(room_data.get("is_boss", false)) and portal_sprite != null:
		if local.distance_to(portal_sprite.position) < 40.0:
			_try_exit("boss")

func _try_exit(dir_name: String) -> void:
	if exited_dirs.has(dir_name):
		return
	exited_dirs[dir_name] = true
	exit_entered.emit(dir_name)

func _alive_enemies() -> int:
	var count := 0
	for child in get_children():
		if child.is_in_group("enemy") and is_instance_valid(child) and not child.is_queued_for_deletion():
			count += 1
	return count

func is_cleared() -> bool:
	return _alive_enemies() == 0 and (not interaction_needed or interaction_done)

func _find_player() -> Node:
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0]
