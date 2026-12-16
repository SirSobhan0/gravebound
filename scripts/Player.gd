class_name Player
extends CharacterBody2D

signal died

@export var move_speed: float = 300.0
@export var max_health_base: float = 100.0
@export var attack_damage: float = 20.0
@export var attack_cooldown: float = 0.6
@export var spell_cooldowns: Array[float] = [1.5, 5.0, 10.0]

var health: float = 100.0
var facing: Vector2 = Vector2.RIGHT
var attack_timer: float = 0.0
var spell_timers: Array[float] = [0.0, 0.0, 0.0]
var melee_range: float = 36.0
var dash_cooldown_timer: float = 0.0
var dash_cd: float = 1.0
var blink_distance: float = 170.0
var invuln: float = 0.0
var shake: float = 0.0
var sprite: Sprite2D = null
var camera: Camera2D = null
var bob: float = 0.0

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 2 | 8
	var body_shape = get_node_or_null("BodyShape")
	if body_shape and body_shape.shape == null:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(22, 26)
		body_shape.shape = rect
	sprite = get_node_or_null("Sprite")
	if sprite:
		sprite.texture = load("res://assets/lich.png")
		sprite.z_index = 5
	camera = get_node_or_null("Camera2D")
	if camera:
		camera.zoom = Vector2(2.6, 2.6)
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 9.0
	_add_shadow(1.1, 0.9)
	var aura := Sprite2D.new()
	aura.texture = load("res://assets/glow.png")
	aura.position = Vector2(0.0, 2.0)
	aura.scale = Vector2(1.5, 1.5)
	aura.modulate = Color(0.45, 0.85, 1.0, 0.22)
	aura.z_index = 3
	add_child(aura)
	spell_cooldowns = [RunState.spell_cd("bolt"), RunState.spell_cd("drain"), RunState.spell_cd("summon")]
	health = max_health_value()
	UIManager.set_health(health, health)
	if not Combat.enemy_died.is_connected(_on_combat_kill):
		Combat.enemy_died.connect(_on_combat_kill)

func _on_combat_kill(_souls: int) -> void:
	if RunState.kill_heal > 0.0 and health > 0.0 and health < max_health_value():
		heal(RunState.kill_heal)

func _add_shadow(sx: float, sy: float) -> void:
	var shadow := Sprite2D.new()
	shadow.texture = load("res://assets/shadow.png")
	shadow.position = Vector2(0.0, 13.0)
	shadow.scale = Vector2(sx, sy)
	shadow.modulate = Color(1, 1, 1, 0.4)
	shadow.z_index = 3
	add_child(shadow)

func max_health_value() -> float:
	return max_health_base + SaveManager.max_health_bonus * 20.0 + RunState.max_hp_bonus

func base_attack() -> float:
	return attack_damage + SaveManager.attack_bonus * 5.0 + RunState.attack_flat

func heal(amount: float) -> void:
	if health <= 0.0:
		return
	health = minf(health + amount, max_health_value())
	UIManager.set_health(health, max_health_value())

func _process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	for i in range(spell_timers.size()):
		spell_timers[i] = maxf(0.0, spell_timers[i] - delta)
	dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	invuln = maxf(0.0, invuln - delta)
	shake = maxf(0.0, shake - delta * 46.0)
	if camera:
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake
	if sprite:
		bob += delta * 5.0
		sprite.position = Vector2(0.0, sin(bob) * 1.4)
		if absf(facing.x) > 0.15:
			sprite.flip_h = facing.x < 0.0

func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("move_up"):
		input_dir.y -= 1.0
	if Input.is_action_pressed("move_down"):
		input_dir.y += 1.0
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1.0
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1.0
	if input_dir.length() > 0.0:
		input_dir = input_dir.normalized()
		facing = input_dir
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0:
		start_blink(input_dir)
	if Input.is_action_just_pressed("sacrifice"):
		sacrifice_minion()
	velocity = input_dir * move_speed * (1.0 + SaveManager.movement_bonus) * RunState.move_mult
	move_and_slide()
	if Input.is_action_just_pressed("attack") and attack_timer <= 0.0:
		attack()
	if Input.is_action_just_pressed("spell_a") and spell_timers[0] <= 0.0:
		_trigger_spell(0)
	if Input.is_action_just_pressed("spell_b") and spell_timers[1] <= 0.0:
		_trigger_spell(1)
	if Input.is_action_just_pressed("spell_c") and spell_timers[2] <= 0.0:
		_trigger_spell(2)

func _trigger_spell(slot: int) -> void:
	cast_spell(slot)
	var keys: Array = ["bolt", "drain", "summon"]
	spell_timers[slot] = RunState.spell_cd(str(keys[slot])) * RunState.spell_cd_mult
	if RunState.arcane_echo_chance > 0.0 and randf() < RunState.arcane_echo_chance:
		spell_timers[slot] = 0.0
		Fx.burst(_host(), global_position, Color(0.65, 0.9, 1.0), 10, 120.0)
		Sfx.play("pickup", 1.4, -6.0)

func start_blink(dir: Vector2) -> void:
	if dash_cooldown_timer > 0.0 or health <= 0.0:
		return
	var blink_dir: Vector2 = dir if dir.length() > 0.0 else facing
	blink_dir = blink_dir.normalized()
	if blink_dir.length() < 0.1:
		blink_dir = Vector2.RIGHT
	var start_pos: Vector2 = global_position
	var target: Vector2 = start_pos + blink_dir * blink_distance
	var space = get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(start_pos + blink_dir * 8.0, target, 8, [get_rid()])
	var hit = space.intersect_ray(query)
	if hit and hit.has("position"):
		target = hit["position"] - blink_dir * 18.0
	var struck: float = 0.0
	var dmg: float = base_attack() * 0.6 * RunState.melee_mult * RunState.blink_mult * RunState.damage_dealt_mult
	for enemy in get_tree().get_nodes_in_group("enemy"):
		var ep: Vector2 = enemy.global_position
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(ep, start_pos, target)
		if ep.distance_to(closest) <= 30.0:
			enemy.take_damage(dmg, "player")
			struck += dmg
	for i in range(4):
		var t: float = float(i) / 4.0
		_spawn_ghost_at(start_pos.lerp(target, t), 0.55 - 0.1 * float(i))
	global_position = target
	dash_cooldown_timer = dash_cd * RunState.dash_cd_mult
	invuln = maxf(invuln, 0.3)
	Sfx.play("cast", 1.7, -4.0)
	Fx.burst(_host(), start_pos, Color(0.55, 0.45, 1.0), 8, 120.0)
	if struck > 0.0 and RunState.lifesteal > 0.0:
		heal(struck * RunState.lifesteal)

func _spawn_ghost_at(pos: Vector2, alpha_mult: float) -> void:
	if sprite == null or sprite.texture == null:
		return
	var host = _host()
	if host == null:
		return
	var g := Sprite2D.new()
	g.texture = sprite.texture
	g.position = pos
	g.flip_h = sprite.flip_h
	g.modulate = Color(0.55, 0.45, 1.0, maxf(0.14, alpha_mult))
	g.z_index = 4
	host.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.28)
	tw.tween_callback(g.queue_free)

func attack() -> void:
	attack_timer = attack_cooldown * RunState.attack_cd_mult
	var is_crit: bool = randf() < (0.05 + SaveManager.crit_chance + RunState.crit_bonus)
	var dmg: float = base_attack() * RunState.melee_mult * RunState.damage_dealt_mult * (1.6 if is_crit else 1.0)
	Sfx.play("crit" if is_crit else "hit", randf_range(0.95, 1.1), -3.0)
	Fx.burst(_host(), global_position + facing * 28.0, Color(0.6, 0.9, 1.0), 5, 90.0)
	var space = get_world_2d().direct_space_state
	var params := PhysicsShapeQueryParameters2D.new()
	var circle := CircleShape2D.new()
	circle.radius = melee_range
	params.shape = circle
	params.transform = Transform2D(0.0, global_position + facing * 26.0)
	params.collision_mask = 2
	params.exclude = [get_rid()]
	var hits = space.intersect_shape(params, 8)
	var total_dealt: float = 0.0
	for hit in hits:
		var body = hit.get("collider")
		if body and body.is_in_group("enemy"):
			body.take_damage(dmg, "player", is_crit)
			total_dealt += dmg
	if total_dealt > 0.0 and RunState.lifesteal > 0.0:
		heal(total_dealt * RunState.lifesteal)

func cast_spell(slot_index: int) -> void:
	if slot_index == 0:
		_cast_bolt()
	elif slot_index == 1:
		_cast_drain()
	else:
		_cast_summon()

func _fire_bolt(dir: Vector2, dmg: float, spd: float, pierce_flag: bool, arc: float = 0.0) -> void:
	var bolt = load("res://scenes/Projectile.tscn").instantiate()
	bolt.owner_team = "player"
	bolt.direction = dir
	bolt.damage = dmg
	bolt.sprite_name = "bolt"
	bolt.speed = spd
	bolt.pierce = pierce_flag
	bolt.arc = arc
	_spawn(bolt, dir * 26.0)

func _cast_bolt() -> void:
	var id: String = RunState.spell_id("bolt")
	var base: float = base_attack() * SaveManager.spell_damage_bonus * RunState.spell_mult * RunState.damage_dealt_mult
	var extra: int = RunState.bolt_extra
	if id == "scattershot":
		for k in range(3):
			var off: float = (float(k) - 1.0) * 0.2
			_fire_bolt(facing.rotated(off), base * 0.9, 540.0, false, (float(k) - 1.0) * 1.1)
	elif id == "lance":
		_fire_bolt(facing, base * 2.2, 900.0, true)
	elif id == "grave_volley":
		for k in range(5):
			var offv: float = (float(k) - 2.0) * 0.17
			_fire_bolt(facing.rotated(offv), base * 0.65, 520.0, false, (float(k) - 2.0) * 0.4)
	else:
		var count: int = 1 + extra
		for k in range(count):
			var off2: float = 0.0
			if count > 1:
				off2 = (float(k) - float(count - 1) / 2.0) * 0.16
			_fire_bolt(facing.rotated(off2), base * 1.25, 560.0, false)
	Sfx.play("cast", 1.0, -3.0)

func _cast_drain() -> void:
	var id: String = RunState.spell_id("drain")
	var base: float = base_attack() * SaveManager.spell_damage_bonus * RunState.spell_mult * RunState.damage_dealt_mult
	if id == "soul_rend":
		_cast_soul_rend(base)
		return
	var radius: float = 140.0
	var mult: float = 0.9
	var flat_heal: float = 14.0
	var leech: float = 0.0
	var burst_color := Color(1.0, 0.35, 0.45)
	if id == "blood_nova":
		radius = 200.0
		mult = 1.3
		flat_heal = 0.0
		leech = 0.25
		burst_color = Color(1.0, 0.2, 0.25)
	elif id == "crimson_siphon":
		radius = 160.0
		mult = 1.0
		flat_heal = 10.0
		leech = 0.2
	var dealt: float = 0.0
	for body in get_tree().get_nodes_in_group("enemy"):
		if global_position.distance_to(body.global_position) < radius:
			var d: float = base * mult
			body.take_damage(d, "player")
			dealt += d
	var host = _host()
	if host:
		Fx.burst(host, global_position, burst_color, 14, radius * 0.9)
	Sfx.play("drain", 1.0, -2.0)
	if dealt > 0.0:
		heal(flat_heal + dealt * leech)

func _cast_soul_rend(base: float) -> void:
	var best = null
	var best_dist: float = 230.0
	for body in get_tree().get_nodes_in_group("enemy"):
		if body == null or not is_instance_valid(body):
			continue
		var d: float = global_position.distance_to(body.global_position)
		if d < best_dist:
			best = body
			best_dist = d
	var host = _host()
	if best != null:
		var dmg: float = base * 2.6
		best.take_damage(dmg, "player")
		heal(dmg * 0.18)
		if host:
			Fx.burst(host, best.global_position, Color(1.0, 0.35, 0.5), 16, 170.0)
		Sfx.play("drain", 1.0, -2.0)
	else:
		if host:
			Fx.burst(host, global_position, Color(0.6, 0.4, 0.7), 6, 80.0)
		Sfx.play("ui", 0.6, -4.0)

func _cast_summon() -> void:
	var id: String = RunState.spell_id("summon")
	var existing: int = get_tree().get_nodes_in_group("minion").size()
	var want: int = 2 if id == "bone_host" else 1
	var kinds: Array = RoomGenerator.minion_types()
	var spawned := 0
	for i in range(want):
		if existing + spawned >= RunState.minion_cap:
			break
		var minion = load("res://scenes/Minion.tscn").instantiate()
		minion.position = global_position + Vector2(randf_range(-30.0, 30.0), randf_range(-30.0, 30.0))
		var kind: String = str(kinds[randi() % kinds.size()])
		var hp: float = 40.0
		var dmg: float = 10.0
		var spd: float = 140.0
		if id == "bone_archer":
			kind = "Bone Archer"
		elif id == "bone_colossus":
			kind = "Bone Colossus"
			hp = 130.0
			dmg = 22.0
			spd = 95.0
		minion.setup(hp * SaveManager.minion_health_bonus, dmg, spd, kind)
		_spawn(minion)
		spawned += 1
	if spawned > 0:
		var host = _host()
		if host:
			Fx.burst(host, global_position, Color(0.55, 1.0, 0.65), 8, 90.0)
		Sfx.play("raise", 1.0, -3.0)
	else:
		Sfx.play("ui", 0.6, -4.0)

func sacrifice_minion() -> void:
	var minions = get_tree().get_nodes_in_group("minion")
	if minions.is_empty():
		return
	var best = null
	var best_dist: float = 1e9
	for m in minions:
		var d: float = global_position.distance_to(m.global_position)
		if d < best_dist:
			best = m
			best_dist = d
	if best == null or best_dist > 160.0:
		return
	var host = _host()
	if host:
		Fx.burst(host, best.global_position, Color(0.7, 1.0, 0.75), 14, 150.0)
	best.queue_free()
	heal(25.0)
	Sfx.play("drain", 1.2, -3.0)

func _spawn(node: Node, offset: Vector2 = Vector2.ZERO) -> void:
	var host = _host()
	if host:
		if node is Node2D and host == get_parent():
			node.position = position + offset
		host.add_child(node)

func _host() -> Node:
	var cs = get_tree().current_scene
	if cs != null:
		return cs
	return get_parent()

func take_damage(amount: float, source: String) -> void:
	if source == "player" or health <= 0.0 or invuln > 0.0:
		return
	amount *= RunState.damage_taken_mult
	health -= amount
	UIManager.set_health(maxf(health, 0.0), max_health_value())
	shake = minf(shake + 6.0 + amount * 0.35, 16.0)
	invuln = 0.35
	Fx.spawn_damage(_host(), global_position + Vector2(0.0, -26.0), amount, false, Color(1.0, 0.45, 0.45))
	Fx.flash(self)
	Sfx.play("hurt", 1.0, -2.0)
	if health <= 0.0:
		health = 0.0
		died.emit()
		Combat.kill_player()
		queue_free()
