extends CharacterBody2D

var max_health: float = 500.0
var health: float = 500.0
var damage: float = 20.0
var speed: float = 70.0
var soul_value: int = 100
var kind: String = "warden"
var boss_name: String = "Ossuary Warden"
var phase: int = 1
var ring_timer: float = 1.6
var charge_cd: float = 2.6
var charge_windup: float = 0.0
var charge_timer: float = 0.0
var charge_dir: Vector2 = Vector2.RIGHT
var summon_timer: float = 6.0
var teleport_timer: float = 5.0
var contact_timer: float = 0.0
var spiral_angle: float = 0.0
var sprite: Sprite2D = null
var dead: bool = false

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("boss")
	collision_layer = 2
	collision_mask = 1 | 8
	var shape = get_node_or_null("BodyShape")
	if shape and shape.shape == null:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(30, 34)
		shape.shape = rect
	sprite = get_node_or_null("Sprite")
	if sprite:
		sprite.z_index = 7
	var shadow := Sprite2D.new()
	shadow.texture = load("res://assets/shadow.png")
	shadow.position = Vector2(0.0, 16.0)
	shadow.scale = Vector2(1.6, 1.3)
	shadow.modulate = Color(1, 1, 1, 0.45)
	shadow.z_index = 4
	add_child(shadow)
	var aura := Sprite2D.new()
	aura.texture = load("res://assets/glow.png")
	aura.scale = Vector2(2.8, 2.8)
	aura.modulate = Color(0.75, 0.4, 1.0, 0.3)
	aura.z_index = 3
	add_child(aura)

func setup(hp: float, dmg: float, spd: float, kind_value: String = "warden") -> void:
	max_health = hp
	health = hp
	damage = dmg
	speed = spd
	kind = kind_value
	boss_name = RoomGenerator.boss_display_name(kind)
	if sprite == null:
		sprite = get_node_or_null("Sprite")
	if sprite:
		var path: String = RoomGenerator.boss_sprite(kind)
		if ResourceLoader.exists(path):
			sprite.texture = load(path)
		sprite.z_index = 7
	UIManager.set_boss(boss_name, health, max_health)
	Sfx.play("boss", 0.7, -2.0)

func _physics_process(delta: float) -> void:
	if dead:
		return
	contact_timer = maxf(0.0, contact_timer - delta)
	var player = _nearest_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to_p: Vector2 = player.global_position - global_position
	var dist: float = to_p.length()
	var dir: Vector2 = to_p.normalized() if dist > 0.01 else Vector2.RIGHT
	if phase == 1 and health <= max_health * 0.5:
		phase = 2
		Sfx.play("boss", 1.25, -1.0)
		Fx.burst(get_tree().current_scene, global_position, Color(1.0, 0.4, 0.9), 22, 200.0)
	match kind:
		"sovereign":
			_ai_sovereign(delta, player, dir, dist)
		"regent":
			_ai_regent(delta, player, dir, dist)
		"choir":
			_ai_choir(delta, player, dir, dist)
		"devourer":
			_ai_devourer(delta, player, dir, dist)
		"tyrant":
			_ai_tyrant(delta, player, dir, dist)
		"widow":
			_ai_widow(delta, player, dir, dist)
		_:
			_ai_warden(delta, player, dir, dist)
	move_and_slide()
	var touch = _nearest_player()
	if touch != null and charge_timer <= 0.0:
		if global_position.distance_to(touch.global_position) < 34.0 and contact_timer <= 0.0:
			touch.take_damage(damage * 0.5, "enemy")
			contact_timer = 0.9

func _ai_warden(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	velocity = dir * speed
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 1.8 if phase == 1 else 1.2
		_fire_ring(8 if phase == 1 else 12, 210.0, randf() * TAU)
	charge_cd -= delta
	if charge_timer > 0.0:
		charge_timer -= delta
		velocity = charge_dir * speed * 4.6
		if dist < 34.0 and contact_timer <= 0.0:
			player.take_damage(damage, "enemy")
			contact_timer = 0.9
	elif charge_windup > 0.0:
		charge_windup -= delta
		charge_dir = dir
		velocity = Vector2.ZERO
	elif charge_cd <= 0.0 and dist < 290.0:
		charge_windup = 0.42
		charge_cd = 3.0 if phase == 2 else 3.8
		charge_dir = dir
	if phase == 2:
		summon_timer -= delta
		if summon_timer <= 0.0:
			summon_timer = 9.0
			_summon(2)

func _ai_sovereign(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	var strafe := Vector2(-dir.y, dir.x) * sin(float(Time.get_ticks_msec()) * 0.0015)
	var move_dir: Vector2 = dir * (0.35 if dist > 200.0 else -0.2) + strafe
	velocity = move_dir.normalized() * speed * 1.2
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 0.5 if phase == 2 else 0.75
		spiral_angle += 0.42
		_fire_spiral(3 if phase == 2 else 2, spiral_angle)
	teleport_timer -= delta
	if teleport_timer <= 0.0:
		teleport_timer = 5.0 if phase == 2 else 7.0
		_teleport_near(player)
	if phase == 2:
		summon_timer -= delta
		if summon_timer <= 0.0:
			summon_timer = 12.0
			_summon(1)

func _ai_regent(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	velocity = dir * speed
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 1.5 if phase == 1 else 1.0
		_fire_ring(10 if phase == 1 else 14, 230.0, randf() * TAU)
	charge_cd -= delta
	if charge_timer > 0.0:
		charge_timer -= delta
		velocity = charge_dir * speed * 4.8
		if dist < 34.0 and contact_timer <= 0.0:
			player.take_damage(damage * 1.2, "enemy")
			contact_timer = 0.9
	elif charge_windup > 0.0:
		charge_windup -= delta
		charge_dir = dir
		velocity = Vector2.ZERO
	elif charge_cd <= 0.0 and dist < 300.0:
		charge_windup = 0.38
		charge_cd = 3.4 if phase == 1 else 2.4
		charge_dir = dir
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = 10.0 if phase == 1 else 8.0
		_summon(2 if phase == 2 else 1)
	teleport_timer -= delta
	if teleport_timer <= 0.0:
		teleport_timer = 8.0 if phase == 1 else 6.0
		_teleport_near(player)

func _ai_choir(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	# Floats in slow circles, weaves spirals, teleports and calls acolytes.
	var strafe := Vector2(-dir.y, dir.x) * 0.6
	velocity = (strafe - dir * 0.25).normalized() * speed * 0.9
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 0.42 if phase == 2 else 0.62
		spiral_angle += 0.5
		_fire_spiral(3 if phase == 2 else 2, spiral_angle)
		if phase == 2:
			_fire_ring(8, 190.0, spiral_angle * -1.0)
	teleport_timer -= delta
	if teleport_timer <= 0.0:
		teleport_timer = 4.5 if phase == 2 else 6.5
		_teleport_near(player)
		_fire_ring(10 if phase == 2 else 6, 200.0, randf() * TAU)
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = 11.0 if phase == 2 else 14.0
		_summon_kind(2 if phase == 2 else 1, "Choir Acolyte")

func _ai_devourer(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	# A charging maw: heavy bites, ring bursts and trailing orbs.
	velocity = dir * speed * 1.1
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 1.3 if phase == 1 else 0.9
		_fire_ring(12 if phase == 2 else 9, 220.0, randf() * TAU)
	charge_cd -= delta
	if charge_timer > 0.0:
		charge_timer -= delta
		velocity = charge_dir * speed * 4.4
		if dist < 40.0 and contact_timer <= 0.0:
			player.take_damage(damage * 1.3, "enemy")
			contact_timer = 0.9
	elif charge_windup > 0.0:
		charge_windup -= delta
		charge_dir = dir
		velocity = Vector2.ZERO
	elif charge_cd <= 0.0 and dist < 320.0:
		charge_windup = 0.4
		charge_cd = 3.0 if phase == 1 else 2.2
		charge_dir = dir
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = 12.0 if phase == 1 else 9.0
		_summon_kind(2 if phase == 2 else 1, "Cinder Bomber")
	if phase == 2:
		teleport_timer -= delta
		if teleport_timer <= 0.0:
			teleport_timer = 7.0
			_teleport_near(player)

func _ai_tyrant(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	# The Bone Tyrant: a slow crowned juggernaut. Aimed bone fans, a thunderous
	# charge, and thrall servants called from the floor.
	velocity = dir * speed * 0.85
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 1.5 if phase == 1 else 1.0
		_fire_fan(5 if phase == 2 else 3, 0.2, dir, 240.0)
		if phase == 2:
			_fire_ring(10, 170.0, randf() * TAU)
	charge_cd -= delta
	if charge_timer > 0.0:
		charge_timer -= delta
		velocity = charge_dir * speed * 5.0
		if dist < 44.0 and contact_timer <= 0.0:
			player.take_damage(damage * 1.4, "enemy")
			contact_timer = 0.9
	elif charge_windup > 0.0:
		charge_windup -= delta
		charge_dir = dir
		velocity = Vector2.ZERO
	elif charge_cd <= 0.0 and dist < 330.0:
		charge_windup = 0.5
		charge_cd = 3.6 if phase == 2 else 4.6
		charge_dir = dir
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = 11.0 if phase == 1 else 8.0
		_summon_kind(2 if phase == 2 else 1, "Cinder Thrall")
	teleport_timer -= delta
	if teleport_timer <= 0.0:
		teleport_timer = 9.0 if phase == 2 else 12.0
		_teleport_near(player)

func _ai_widow(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	# The Ashen Widow: skitters sideways, lays crossing fans, calls her brood.
	var strafe := Vector2(-dir.y, dir.x) * sin(float(Time.get_ticks_msec()) * 0.0022) * 0.9
	velocity = (dir * (0.3 if dist > 190.0 else -0.25) + strafe).normalized() * speed * 1.35
	ring_timer -= delta
	if ring_timer <= 0.0:
		ring_timer = 0.95 if phase == 2 else 1.3
		spiral_angle += 0.37
		_fire_fan(4 if phase == 2 else 3, 0.28, dir.rotated(spiral_angle * 0.2), 235.0)
		_fire_ring(8 if phase == 2 else 6, 185.0, -spiral_angle)
	teleport_timer -= delta
	if teleport_timer <= 0.0:
		teleport_timer = 4.2 if phase == 2 else 6.0
		_teleport_near(player)
		_fire_ring(10 if phase == 2 else 7, 205.0, randf() * TAU)
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = 12.0 if phase == 2 else 15.0
		_summon_kind(2 if phase == 2 else 1, "Censer Wraith" if phase == 2 else "Cinder Thrall")

func _fire_fan(count: int, spread: float, aim_dir: Vector2, spd: float) -> void:
	for i in range(count):
		var off: float = (float(i) - float(count - 1) / 2.0) * spread
		_spawn_bullet(aim_dir.rotated(off), spd)

func _fire_ring(count: int, spd: float, offset: float) -> void:
	for i in range(count):
		var ang: float = offset + TAU * float(i) / float(count)
		_spawn_bullet(Vector2(cos(ang), sin(ang)), spd)

func _fire_spiral(count: int, base_angle: float) -> void:
	for i in range(count):
		var ang: float = base_angle + TAU * float(i) / float(maxi(count, 1))
		_spawn_bullet(Vector2(cos(ang), sin(ang)), 230.0 + 30.0 * float(phase))

func _spawn_bullet(dir: Vector2, spd: float) -> void:
	var orb = load("res://scenes/Projectile.tscn").instantiate()
	orb.position = global_position + dir * 26.0
	orb.direction = dir
	orb.speed = spd
	orb.damage = damage * 0.6
	orb.owner_team = "enemy"
	orb.sprite_name = "orb"
	orb.life = 2.6
	var parent = get_parent()
	if parent:
		parent.add_child(orb)

func _summon(count_p: int) -> void:
	_summon_kind(count_p, "Hollow Husk")

func _summon_kind(count_p: int, enemy_name: String) -> void:
	var parent = get_parent()
	if parent == null:
		return
	var stats: Dictionary = RoomGenerator.enemy_stats(enemy_name, 2)
	for i in range(count_p):
		var e = load("res://scenes/Enemy.tscn").instantiate()
		e.position = global_position + Vector2(randf_range(-55.0, 55.0), randf_range(-55.0, 55.0))
		parent.add_child(e)
		e.setup(stats["hp"], stats["dmg"], stats["speed"], stats["color"], enemy_name)
	Fx.burst(get_tree().current_scene, global_position, Color(0.7, 0.5, 1.0), 12, 140.0)

func _teleport_near(player: Node) -> void:
	var ang: float = randf() * TAU
	var spot: Vector2 = player.global_position + Vector2(cos(ang), sin(ang)) * randf_range(130.0, 175.0)
	spot.x = clampf(spot.x, 70.0, 410.0)
	spot.y = clampf(spot.y, 70.0, 290.0)
	global_position = spot
	Fx.burst(get_tree().current_scene, global_position, Color(0.8, 0.5, 1.0), 12, 150.0)

func _nearest_player() -> Node:
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0]

func take_damage(amount: float, source: String = "player", crit: bool = false) -> void:
	if source != "player" or dead or health <= 0.0:
		return
	health -= amount
	UIManager.set_boss(boss_name, maxf(health, 0.0), max_health)
	var host = get_tree().current_scene
	if host == null:
		host = get_parent()
	Fx.flash(self)
	Fx.spawn_damage(host, global_position + Vector2(0.0, -40.0), amount, crit, Color(1.0, 0.8, 1.0))
	if health <= 0.0:
		health = 0.0
		dead = true
		var value: int = int(round(float(soul_value) * RunState.souls_mult * SaveManager.soul_gain_bonus))
		Combat.add_souls(value)
		UIManager.add_souls(value)
		UIManager.clear_boss()
		RunState.add_relic(RunState.roll_relic_choice())
		RunState.add_item(RunState.roll_item_choice())
		if host:
			Fx.burst(host, global_position, Color(0.85, 0.5, 1.0), 28, 220.0)
			Fx.spawn_damage(host, global_position + Vector2(0.0, -50.0), float(value), true, Color(0.8, 0.9, 1.0))
		Sfx.play("death", 0.7, -1.0)
		queue_free()
