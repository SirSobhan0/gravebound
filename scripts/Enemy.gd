extends CharacterBody2D

var max_health: float = 30.0
var health: float = 30.0
var damage: float = 8.0
var speed: float = 100.0
var soul_value: int = 10
var enemy_name: String = "Hollow Husk"
var kind: String = "melee"
var elite: bool = false
var contact_timer: float = 0.0
var shoot_timer: float = 0.8
var charge_cd: float = 1.6
var charge_windup: float = 0.0
var charge_timer: float = 0.0
var charge_dir: Vector2 = Vector2.RIGHT
var orbit_angle: float = 0.0
var sprite: Sprite2D = null
var hp_fill: ColorRect = null
var hp_bg: ColorRect = null
var dead: bool = false

func _ready() -> void:
	add_to_group("enemy")
	collision_layer = 2
	collision_mask = 1 | 8
	var shape = get_node_or_null("BodyShape")
	if shape and shape.shape == null:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(20, 22)
		shape.shape = rect
	sprite = get_node_or_null("Sprite")
	if sprite:
		sprite.z_index = 6
	var shadow := Sprite2D.new()
	shadow.texture = load("res://assets/shadow.png")
	shadow.position = Vector2(0.0, 11.0)
	shadow.modulate = Color(1, 1, 1, 0.35)
	shadow.z_index = 4
	add_child(shadow)
	_build_hp_bar()

func _build_hp_bar() -> void:
	hp_bg = ColorRect.new()
	hp_bg.color = Color(0.08, 0.06, 0.1, 0.9)
	hp_bg.position = Vector2(-13.0, -30.0)
	hp_bg.size = Vector2(26.0, 4.0)
	hp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_bg.z_index = 20
	add_child(hp_bg)
	hp_fill = ColorRect.new()
	hp_fill.color = Color(0.9, 0.3, 0.32, 1.0)
	hp_fill.position = Vector2(-12.0, -29.0)
	hp_fill.size = Vector2(24.0, 2.0)
	hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_fill.z_index = 21
	add_child(hp_fill)

func _update_hp_bar() -> void:
	if hp_fill == null:
		return
	var ratio: float = 0.0
	if max_health > 0.0:
		ratio = clampf(health / max_health, 0.0, 1.0)
	hp_fill.size.x = 24.0 * ratio

func setup(hp: float, dmg: float, spd: float, color: Color = Color(0.9, 0.5, 0.5, 1.0), name_value: String = "Hollow Husk", elite_value: bool = false) -> void:
	max_health = hp
	health = hp
	damage = dmg
	speed = spd
	enemy_name = name_value
	kind = RoomGenerator.enemy_kind(enemy_name)
	shoot_timer = randf_range(0.6, 1.6)
	charge_cd = randf_range(0.8, 1.8)
	orbit_angle = randf() * TAU
	_apply_sprite(color)
	if elite_value:
		elite = true
		max_health *= 2.2
		health = max_health
		damage *= 1.35
		speed *= 0.9
		soul_value = 40
		scale = Vector2(1.5, 1.5)
		var aura := Sprite2D.new()
		aura.texture = load("res://assets/glow.png")
		aura.scale = Vector2(1.5, 1.5)
		aura.modulate = Color(1.0, 0.8, 0.3, 0.4)
		aura.z_index = 4
		add_child(aura)
		hp_bg.position = Vector2(-9.0, -22.0)
		hp_fill.position = Vector2(-8.0, -21.0)

func _apply_sprite(color: Color = Color(1, 1, 1)) -> void:
	if sprite == null:
		sprite = get_node_or_null("Sprite")
	if sprite == null:
		return
	var path: String = RoomGenerator.enemy_sprite(enemy_name)
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	sprite.modulate = color.lerp(Color(1, 1, 1, 1), 0.55)
	sprite.z_index = 6

func _physics_process(delta: float) -> void:
	if dead:
		return
	contact_timer = maxf(0.0, contact_timer - delta)
	shoot_timer = maxf(0.0, shoot_timer - delta)
	charge_cd = maxf(0.0, charge_cd - delta)
	var player = _nearest_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to_p: Vector2 = player.global_position - global_position
	var dist: float = to_p.length()
	var dir: Vector2 = to_p.normalized() if dist > 0.01 else Vector2.RIGHT
	match kind:
		"ranged":
			if dist < 170.0:
				velocity = -dir * speed * 0.85
			elif dist > 240.0:
				velocity = dir * speed
			else:
				velocity = Vector2(-dir.y, dir.x) * speed * 0.4
			if shoot_timer <= 0.0 and dist < 350.0:
				shoot_timer = 1.8
				_fire(dir)
		"tank":
			velocity = dir * speed
		"charger":
			_run_charger(delta, player, dir, dist)
		"orbiter":
			orbit_angle += delta * 1.5
			var around: Vector2 = player.global_position + Vector2(cos(orbit_angle), sin(orbit_angle)) * 120.0
			var to_around: Vector2 = around - global_position
			if to_around.length() > 6.0:
				velocity = to_around.normalized() * speed
			else:
				velocity = Vector2.ZERO
			if shoot_timer <= 0.0 and dist < 320.0:
				shoot_timer = 2.4
				_fire(dir)
		"reaver":
			if charge_timer > 0.0:
				charge_timer -= delta
				velocity = charge_dir * speed * 2.0
			else:
				velocity = dir * speed
				if dist < 140.0 and charge_cd <= 0.0:
					charge_cd = 1.4
					charge_timer = 0.26
					charge_dir = dir
		_:
			velocity = dir * speed
	move_and_slide()
	if kind != "charger":
		var touch = _nearest_player()
		if touch != null:
			var dd: float = global_position.distance_to(touch.global_position)
			if dd < 28.0 and contact_timer <= 0.0:
				touch.take_damage(damage * 0.6, "enemy")
				contact_timer = 0.9
				if RunState.thorns > 0.0:
					take_damage(RunState.thorns, "player")

func _run_charger(delta: float, player: Node, dir: Vector2, dist: float) -> void:
	if charge_windup > 0.0:
		charge_windup -= delta
		charge_dir = dir
		velocity = Vector2.ZERO
		if charge_windup <= 0.0:
			charge_timer = 0.3
	elif charge_timer > 0.0:
		charge_timer -= delta
		velocity = charge_dir * speed * 3.4
		var reach: float = 32.0 * scale.x
		if dist < reach and contact_timer <= 0.0:
			player.take_damage(damage, "enemy")
			contact_timer = 0.9
			charge_timer = 0.0
			if RunState.thorns > 0.0:
				take_damage(RunState.thorns, "player")
	else:
		velocity = dir * speed
		if dist < 160.0 and charge_cd <= 0.0:
			charge_windup = 0.42
			charge_cd = 2.0

func _fire(dir: Vector2) -> void:
	var orb = load("res://scenes/Projectile.tscn").instantiate()
	orb.position = global_position + dir * 20.0
	orb.direction = dir
	orb.speed = 300.0
	orb.damage = damage * 0.7
	orb.owner_team = "enemy"
	orb.sprite_name = "orb"
	orb.life = 2.4
	var host = get_parent()
	if host == null:
		host = get_tree().current_scene
	if host:
		host.add_child(orb)
	Sfx.play("cast", 0.7, -10.0)

func _nearest_player() -> Node:
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	var best = players[0]
	var best_dist: float = global_position.distance_to(best.global_position)
	for p in players:
		var d: float = global_position.distance_to(p.global_position)
		if d < best_dist:
			best = p
			best_dist = d
	return best

func take_damage(amount: float, source: String = "player", crit: bool = false) -> void:
	if source != "player" or dead or health <= 0.0:
		return
	health -= amount
	_update_hp_bar()
	Fx.flash(self)
	var host = get_tree().current_scene
	if host == null:
		host = get_parent()
	Fx.spawn_damage(host, global_position + Vector2(0.0, -26.0), amount, crit, Color(1, 1, 1))
	if health <= 0.0:
		health = 0.0
		dead = true
		_die(host)

func _die(host: Node) -> void:
	var value: int = int(round(float(soul_value) * RunState.souls_mult * SaveManager.soul_gain_bonus))
	Combat.add_souls(value)
	UIManager.add_souls(value)
	RunState.add_ring_xp(RunState.RING_XP_PER_KILL * (2 if elite else 1))
	if host:
		Fx.burst(host, global_position, Color(0.6, 0.9, 1.0), 10, 140.0)
		Fx.soul_popup(host, global_position, value)
		var orb = load("res://scenes/SoulOrb.tscn").instantiate()
		orb.position = global_position
		host.add_child(orb)
	Sfx.play("death", 1.0, -4.0)
	queue_free()
