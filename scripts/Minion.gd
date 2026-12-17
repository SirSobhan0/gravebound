class_name Minion
extends CharacterBody2D

var health: float = 40.0
var max_health: float = 40.0
var damage: float = 10.0
var speed: float = 140.0
var attack_timer: float = 0.0
var kind: String = "Skeleton"
var sprite: Sprite2D = null
var is_party: bool = false
var party_index: int = -1
var display_name: String = ""
var tint: Color = Color(1, 1, 1, 1)
var follow_target: Node = null
var name_label: Label = null
var sprite_path: String = ""
var bob: float = 0.0
var party_skills: Array = []
var skill_timer: float = 2.5
var look_scale: float = 1.0

func _ready() -> void:
	add_to_group("minion")
	if is_party:
		remove_from_group("minion")
		add_to_group("party")
	collision_layer = 4
	collision_mask = 2 | 8
	var body_shape = get_node_or_null("BodyShape")
	if body_shape and body_shape.shape == null:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(18, 22)
		body_shape.shape = rect
	sprite = get_node_or_null("Sprite")
	_apply_sprite()
	var shadow := Sprite2D.new()
	shadow.texture = load("res://assets/shadow.png")
	shadow.position = Vector2(0.0, 11.0)
	shadow.modulate = Color(1, 1, 1, 0.35)
	shadow.z_index = 3
	add_child(shadow)
	_build_label()

func setup(hp: float, dmg: float, spd: float, kind_value: String = "Skeleton") -> void:
	max_health = hp
	health = hp
	damage = dmg
	speed = spd
	kind = kind_value
	_apply_sprite()

func configure_party(member: Dictionary) -> void:
	is_party = true
	party_index = int(member.get("index", -1))
	display_name = str(member.get("klass", "Ally"))
	kind = str(member.get("klass", "Ally"))
	tint = member.get("tint", Color(1, 1, 1, 1))
	sprite_path = str(member.get("sprite", ""))
	party_skills = member.get("skills", [])
	look_scale = float(member.get("scale", 1.0))
	max_health = float(member.get("hp", 60.0))
	health = max_health
	damage = float(member.get("dmg", 10.0))
	speed = float(member.get("speed", 130.0))
	if is_in_group("minion"):
		remove_from_group("minion")
	if not is_in_group("party"):
		add_to_group("party")
	_apply_sprite()
	if name_label == null:
		_build_label()
	_refresh_label()

func _build_label() -> void:
	if display_name == "" or name_label != null:
		return
	name_label = Label.new()
	name_label.text = display_name
	name_label.position = Vector2(-40.0, -44.0)
	name_label.size = Vector2(80.0, 16.0)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 10)
	name_label.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0, 0.9))
	name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	name_label.add_theme_constant_override("outline_size", 3)
	name_label.z_index = 30
	add_child(name_label)

func _refresh_label() -> void:
	if name_label:
		name_label.text = display_name

func _apply_sprite() -> void:
	if sprite == null:
		sprite = get_node_or_null("Sprite")
	if sprite == null:
		return
	var path := "res://assets/minion_skeleton.png"
	if is_party:
		path = sprite_path if sprite_path != "" and ResourceLoader.exists(sprite_path) else "res://assets/human.png"
	elif kind == "Bone Archer":
		path = "res://assets/minion_archer.png"
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	sprite.z_index = 6
	if kind == "Bone Colossus" and not is_party:
		sprite.scale = Vector2(1.55, 1.55)
		sprite.modulate = Color(0.82, 0.74, 1.0, 1.0)
	else:
		sprite.scale = Vector2(look_scale, look_scale)
		sprite.modulate = tint

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	bob += delta * 5.0
	if sprite:
		sprite.position.y = sin(bob) * 1.2
	var target = _find_target()
	if is_party and not party_skills.is_empty():
		skill_timer -= delta
		if target != null and skill_timer <= 0.0:
			skill_timer = 5.0
			_cast_party_skill(target)
	if target == null:
		_follow_leader(delta)
		return
	var dist: float = global_position.distance_to(target.global_position)
	var dir = (target.global_position - global_position).normalized()
	if kind == "Bone Archer":
		if dist < 230.0:
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				_fire_arrow(dir)
				attack_timer = 1.4
		else:
			velocity = dir * speed
	else:
		var reach: float = 30.0
		if kind == "Bone Colossus":
			reach = 42.0
		if dist < reach:
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				target.take_damage(damage, "minion")
				attack_timer = 1.0
		else:
			velocity = dir * speed
	move_and_slide()

func _follow_leader(_delta: float) -> void:
	var leader = _leader()
	if leader == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to_leader: Vector2 = leader.global_position - global_position
	var dist: float = to_leader.length()
	if dist > 130.0:
		velocity = to_leader.normalized() * speed * 1.1
	else:
		velocity = Vector2.ZERO
	move_and_slide()

func _leader() -> Node:
	if follow_target != null and is_instance_valid(follow_target):
		return follow_target
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0]

func _fire_arrow(dir: Vector2) -> void:
	var bolt = load("res://scenes/Projectile.tscn").instantiate()
	bolt.owner_team = "player"
	bolt.direction = dir
	bolt.damage = damage
	bolt.position = global_position
	bolt.sprite_name = "arrow"
	var host = get_tree().current_scene
	if host == null:
		host = get_parent()
	if host:
		host.add_child(bolt)
	Sfx.play("cast", 1.2, -10.0)

func _cast_party_skill(target: Node) -> void:
	if party_skills.is_empty() or target == null or not is_instance_valid(target):
		return
	var id: String = str(party_skills[0])
	var data: Dictionary = RunState.skill_data(id)
	var dir: Vector2 = (target.global_position - global_position).normalized()
	var col: Color = RunState.school_color(str(data.get("school", "iron")))
	var bolt = load("res://scenes/Projectile.tscn").instantiate()
	bolt.owner_team = "player"
	bolt.direction = dir
	bolt.damage = damage * 1.15
	bolt.position = global_position
	bolt.sprite_name = "bolt" if str(data.get("effect", "bolt")) == "bolt" else "orb"
	bolt.speed = 430.0
	var host = get_tree().current_scene
	if host == null:
		host = get_parent()
	if host:
		host.add_child(bolt)
	Fx.burst(host, global_position + dir * 16.0, col, 8, 90.0)
	Sfx.play("cast", 1.35, -12.0)

func _find_target() -> Node:
	var enemies = get_tree().get_nodes_in_group("enemy")
	var best: Node = null
	var best_key: Array = []
	for e in enemies:
		if e == null or not is_instance_valid(e):
			continue
		# Only fight what is in the room we can see; enemies in quiet rooms are dormant.
		if not e.is_visible_in_tree():
			continue
		if global_position.distance_to(e.global_position) > 620.0:
			continue
		var key: Array = [PrioConfig.priority_of(e), global_position.distance_to(e.global_position)]
		if best == null or key < best_key:
			best = e
			best_key = key
	return best

func take_damage(amount: float, source: String, crit: bool = false) -> void:
	if source == "minion" or health <= 0.0:
		return
	health -= amount
	Fx.flash(self)
	if health <= 0.0:
		health = 0.0
		if is_party:
			RunState.party_member_died(party_index)
			Sfx.play("hurt", 0.8, -6.0)
		queue_free()
