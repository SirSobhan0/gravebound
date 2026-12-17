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
var affix: String = ""
var damage_reduction: float = 0.0
var heal_timer: float = 2.6
var fuse: float = -1.0
var exploded: bool = false
var from_split: bool = false
var anim_time: float = 0.0
var base_sprite_scale: Vector2 = Vector2(1.0, 1.0)
var special_timer: float = 3.0
var slam_timer: float = 3.0
var shot_windup: float = 0.0
var shot_dir: Vector2 = Vector2.RIGHT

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
		base_sprite_scale = sprite.scale
		sprite.scale = base_sprite_scale * 0.25
		var pop := create_tween()
		pop.tween_property(sprite, "scale", base_sprite_scale, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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

func setup(hp: float, dmg: float, spd: float, color: Color = Color(0.9, 0.5, 0.5, 1.0), name_value: String = "Hollow Husk", elite_value: bool = false, affix_value: String = "") -> void:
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
		base_sprite_scale = Vector2(1.5, 1.5)
		var aura := Sprite2D.new()
		aura.texture = load("res://assets/glow.png")
		aura.scale = Vector2(1.5, 1.5)
		aura.modulate = Color(1.0, 0.8, 0.3, 0.4)
		aura.z_index = 4
		add_child(aura)
		hp_bg.position = Vector2(-9.0, -22.0)
		hp_fill.position = Vector2(-8.0, -21.0)
	if affix_value != "":
		_apply_affix(affix_value)

func _apply_affix(id: String) -> void:
	affix = id
	var aura := Sprite2D.new()
	aura.texture = load("res://assets/glow.png")
	aura.scale = Vector2(1.7, 1.7)
	aura.z_index = 4
	if id == "frenzied":
		speed *= 1.4
		damage *= 1.1
		aura.modulate = Color(1.0, 0.3, 0.3, 0.45)
	elif id == "warded":
		damage_reduction = 0.35
		aura.modulate = Color(0.4, 0.7, 1.0, 0.5)
	elif id == "volatile":
		aura.modulate = Color(1.0, 0.6, 0.2, 0.5)
	add_child(aura)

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
	anim_time += delta
	if sprite:
		sprite.position.y = sin(anim_time * 6.0 + global_position.x * 0.05) * 1.3
		if charge_windup > 0.0 or fuse >= 0.0:
			sprite.modulate = Color(1.0, 0.7, 0.7).lerp(Color(1, 1, 1), 0.5 + 0.5 * sin(anim_time * 26.0))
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
		"bomber":
			if fuse >= 0.0:
				fuse -= delta
				velocity = Vector2.ZERO
				if sprite:
					sprite.modulate = Color(1.0, 0.5, 0.3).lerp(Color(1, 1, 1), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03))
				if fuse <= 0.0:
					dead = true
					_explode()
					_die(_host())
					return
			elif dist < 52.0:
				fuse = 0.55
				velocity = Vector2.ZERO
			else:
				velocity = dir * speed
		"healer":
			if dist < 150.0:
				velocity = -dir * speed * 0.8
			elif dist > 220.0:
				velocity = dir * speed
			else:
				velocity = Vector2(-dir.y, dir.x) * speed * 0.4
			heal_timer -= delta
			if heal_timer <= 0.0:
				heal_timer = 2.8
				_heal_allies()
		"mirror":
			# Teleports around the player and fires three-way volleys.
			velocity = (Vector2(-dir.y, dir.x) * 0.6 - dir * 0.2) * speed
			special_timer -= delta
			if special_timer <= 0.0:
				special_timer = randf_range(3.4, 5.0)
				_teleport_near(player)
				for off in [-0.32, 0.0, 0.32]:
					_fire(dir.rotated(off))
		"summoner":
			# Keeps its distance and calls husks out of the floor.
			if dist < 200.0:
				velocity = -dir * speed
			elif dist > 300.0:
				velocity = dir * speed
			else:
				velocity = Vector2(-dir.y, dir.x) * speed * 0.3
			special_timer -= delta
			if special_timer <= 0.0:
				special_timer = 6.0
				_summon_husk()
		"juggernaut":
			velocity = dir * speed
			slam_timer -= delta
			if slam_timer <= 0.0 and dist < 110.0:
				slam_timer = 4.0
				_ground_slam()
		"censer":
			# Lingers at range and drops choking censer smoke where you stand.
			if dist < 150.0:
				velocity = -dir * speed
			elif dist > 235.0:
				velocity = dir * speed
			else:
				velocity = Vector2(-dir.y, dir.x) * speed * 0.4
			special_timer -= delta
			if special_timer <= 0.0 and dist < 330.0:
				special_timer = 4.6
				_drop_cloud(player)
		"ballista":
			# Immobile sniper: telegraphs a line, then looses a heavy bone bolt.
			if shot_windup > 0.0:
				shot_windup -= delta
				velocity = Vector2.ZERO
				if sprite:
					sprite.modulate = Color(1.0, 0.75, 0.6).lerp(Color(1, 1, 1), 0.5 + 0.5 * sin(anim_time * 28.0))
				if shot_windup <= 0.0:
					_fire_heavy(shot_dir)
			else:
				velocity = dir * speed * 0.5 if dist > 250.0 else Vector2.ZERO
				special_timer -= delta
				if special_timer <= 0.0 and dist < 430.0:
					special_timer = 3.1
					shot_windup = 0.62
					shot_dir = dir
					Fx.ring_wave(_host(), player.global_position, Color(1.0, 0.35, 0.3), 46.0)
					Sfx.play("ui", 0.6, -10.0)
		"thrall":
			# Small, fast and erratic; attacks in packs.
			var wiggle := Vector2(-dir.y, dir.x) * sin(anim_time * 8.0 + global_position.y * 0.05) * 0.5
			velocity = (dir + wiggle).normalized() * speed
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
				_lunge()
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
	Fx.burst(get_tree().current_scene, global_position + dir * 20.0, Color(0.85, 0.5, 1.0), 4, 60.0)
	_lunge()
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

func _lunge() -> void:
	if sprite == null:
		return
	var tw := create_tween()
	tw.tween_property(sprite, "scale", base_sprite_scale * 1.22, 0.06)
	tw.tween_property(sprite, "scale", base_sprite_scale, 0.12)

func _teleport_near(player: Node) -> void:
	var ang: float = randf() * TAU
	var spot: Vector2 = player.global_position + Vector2(cos(ang), sin(ang)) * randf_range(120.0, 170.0)
	spot.x = clampf(spot.x, 60.0, RoomGenerator.ROOM_W - 60.0)
	spot.y = clampf(spot.y, 60.0, RoomGenerator.ROOM_H - 60.0)
	Fx.burst(get_tree().current_scene, global_position, Color(0.75, 0.85, 1.0), 10, 110.0)
	global_position = spot
	Fx.burst(get_tree().current_scene, global_position, Color(0.75, 0.85, 1.0), 10, 110.0)

func _summon_husk() -> void:
	var host = get_parent()
	if host == null:
		return
	if get_tree().get_nodes_in_group("enemy").size() > 24:
		return
	var stats: Dictionary = RoomGenerator.enemy_stats("Hollow Husk", 1)
	var e = load("res://scenes/Enemy.tscn").instantiate()
	e.position = global_position + Vector2(randf_range(-34.0, 34.0), randf_range(-34.0, 34.0))
	host.add_child(e)
	e.setup(stats["hp"], stats["dmg"], stats["speed"], stats["color"], "Hollow Husk")
	Fx.burst(get_tree().current_scene, global_position, Color(0.85, 0.8, 0.6), 10, 90.0)

func _ground_slam() -> void:
	_lunge()
	Fx.burst(get_tree().current_scene, global_position, Color(0.8, 0.85, 1.0), 16, 160.0)
	Sfx.play("boss", 1.3, -8.0)
	var players = get_tree().get_nodes_in_group("player")
	for p in players:
		if global_position.distance_to(p.global_position) < 95.0:
			p.take_damage(damage * 0.9, "enemy")

func _drop_cloud(player: Node) -> void:
	var parent = get_parent()
	if parent == null:
		return
	var cloud = load("res://scripts/PoisonCloud.gd").new()
	cloud.position = player.global_position + Vector2(randf_range(-22.0, 22.0), randf_range(-22.0, 22.0))
	parent.add_child(cloud)
	cloud.setup(64.0, damage * 0.3, 4.5)
	Fx.burst(_host(), global_position, Color(0.5, 0.95, 0.55), 10, 90.0)

func _fire_heavy(dir: Vector2) -> void:
	_lunge()
	Fx.burst(_host(), global_position + dir * 24.0, Color(1.0, 0.6, 0.45), 8, 110.0)
	var orb = load("res://scenes/Projectile.tscn").instantiate()
	orb.position = global_position + dir * 22.0
	orb.direction = dir
	orb.speed = 560.0
	orb.damage = damage
	orb.owner_team = "enemy"
	orb.sprite_name = "arrow"
	orb.life = 2.0
	var host = get_parent()
	if host == null:
		host = get_tree().current_scene
	if host:
		host.add_child(orb)
	Sfx.play("cast", 0.55, -6.0)

func _host() -> Node:
	var host = get_tree().current_scene
	if host == null:
		host = get_parent()
	return host

func _heal_allies() -> void:
	var healed := 0
	for e in get_tree().get_nodes_in_group("enemy"):
		if e == self or e == null or not is_instance_valid(e) or not e.is_visible_in_tree():
			continue
		if global_position.distance_to(e.global_position) > 175.0:
			continue
		if float(e.health) >= float(e.max_health) - 0.1 or float(e.health) <= 0.0:
			continue
		e.health = minf(float(e.max_health), float(e.health) + float(e.max_health) * 0.22)
		if e.has_method("_update_hp_bar"):
			e._update_hp_bar()
		Fx.burst(_host(), e.global_position, Color(0.45, 1.0, 0.65), 6, 70.0)
		healed += 1
	if healed > 0:
		Sfx.play("pickup", 1.3, -10.0)

# Bombers and volatile elites burst when they die: damage the player and spray orbs.
func _explode() -> void:
	if exploded:
		return
	exploded = true
	var host = _host()
	var radius: float = 82.0 if kind == "bomber" else 68.0
	Fx.burst(host, global_position, Color(1.0, 0.55, 0.25), 18, radius * 2.4)
	Sfx.play("hurt", 0.7, -6.0)
	var players = get_tree().get_nodes_in_group("player")
	for p in players:
		if global_position.distance_to(p.global_position) < radius:
			p.take_damage(damage * 1.25, "enemy")
	if host:
		for i in range(6):
			var ang: float = TAU * float(i) / 6.0
			var orb = load("res://scenes/Projectile.tscn").instantiate()
			orb.position = global_position
			orb.direction = Vector2(cos(ang), sin(ang))
			orb.speed = 230.0
			orb.damage = damage * 0.5
			orb.owner_team = "enemy"
			orb.sprite_name = "orb"
			orb.life = 1.2
			host.add_child(orb)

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
	amount *= (1.0 - damage_reduction)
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
	if affix == "volatile" or kind == "bomber":
		_explode()
	var value: int = int(round(float(soul_value) * RunState.souls_mult * SaveManager.soul_gain_bonus * RunState.omen_souls_mult()))
	Combat.add_souls(value)
	UIManager.add_souls(value)
	RunState.add_ring_xp(int(round(float(RunState.RING_XP_PER_KILL * (2 if elite else 1)) * RunState.omen_xp_mult())))
	# Grave Splitters break into two smaller husks when killed.
	if kind == "splitter" and not from_split and host:
		for i in range(2):
			var child = load("res://scenes/Enemy.tscn").instantiate()
			child.position = global_position + Vector2(18.0 if i == 0 else -18.0, randf_range(-10.0, 10.0))
			host.add_child(child)
			if child.has_method("set_from_split"):
				child.set_from_split(true)
			child.setup(max_health * 0.3, damage * 0.6, speed * 1.15, Color(0.6, 0.95, 0.55), "Hollow Husk")
	# Grave Binding: a chance for the slain to rise again as a permanent party ally.
	if not from_split and RunState.raise_chance > 0.0:
		if RunState.try_raise_dead(enemy_name, max_health, damage, speed, Color(1, 1, 1)):
			Fx.burst(host, global_position, Color(0.5, 1.0, 0.6), 18, 150.0)
			Sfx.play("raise", 1.1, -2.0)
	if host:
		Fx.burst(host, global_position, Color(0.6, 0.9, 1.0), 10, 140.0)
		Fx.soul_popup(host, global_position, value)
		var orb = load("res://scenes/SoulOrb.tscn").instantiate()
		orb.position = global_position
		host.add_child(orb)
	Sfx.play("death", 1.0, -4.0)
	queue_free()

func set_from_split(value: bool) -> void:
	from_split = value
