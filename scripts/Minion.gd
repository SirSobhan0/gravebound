class_name Minion
extends CharacterBody2D

var health: float = 40.0
var max_health: float = 40.0
var damage: float = 10.0
var speed: float = 140.0
var attack_timer: float = 0.0
var kind: String = "Skeleton"
var sprite: Sprite2D = null

func _ready() -> void:
	add_to_group("minion")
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

func setup(hp: float, dmg: float, spd: float, kind_value: String = "Skeleton") -> void:
	max_health = hp
	health = hp
	damage = dmg
	speed = spd
	kind = kind_value
	_apply_sprite()

func _apply_sprite() -> void:
	if sprite == null:
		sprite = get_node_or_null("Sprite")
	if sprite == null:
		return
	var path := "res://assets/minion_archer.png" if kind == "Bone Archer" else "res://assets/minion_skeleton.png"
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	sprite.z_index = 6
	if kind == "Bone Colossus":
		sprite.scale = Vector2(1.55, 1.55)
		sprite.modulate = Color(0.82, 0.74, 1.0, 1.0)
	else:
		sprite.scale = Vector2(1.0, 1.0)
		sprite.modulate = Color(1, 1, 1, 1)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var target = _find_target()
	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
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

func _find_target() -> Node:
	var enemies = get_tree().get_nodes_in_group("enemy")
	if enemies.is_empty():
		return null
	var best: Node = enemies[0]
	var best_key: Array = [PrioConfig.priority_of(best), global_position.distance_to(best.global_position)]
	for e in enemies:
		var key: Array = [PrioConfig.priority_of(e), global_position.distance_to(e.global_position)]
		if key < best_key:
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
		queue_free()
