extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 520.0
var damage: float = 25.0
var owner_team: String = "player"
var sprite_name: String = "bolt"
var life: float = 0.0
var pierce: bool = false
var arc: float = 0.0  # lateral sway amplitude (scattershot)
var hit_ids: Dictionary = {}
var _arc_start: Vector2
var _arc_perp: Vector2
var _arc_t: float = 0.0
var _arc_ready: bool = false

func _ready() -> void:
	add_to_group("projectile")
	var shape_node = get_node_or_null("Shape")
	if shape_node and shape_node.shape == null:
		var circle := CircleShape2D.new()
		circle.radius = 6.0
		shape_node.shape = circle
	collision_layer = 0
	collision_mask = 2 if owner_team == "player" else 1
	monitoring = true
	var visual = get_node_or_null("Visual")
	if visual and visual is Sprite2D:
		var tex_name: String = "bolt"
		if owner_team == "enemy":
			tex_name = "orb"
		elif sprite_name == "arrow":
			tex_name = "arrow"
		var path := "res://assets/%s.png" % tex_name
		if ResourceLoader.exists(path):
			visual.texture = load(path)
		visual.z_index = 12
		if direction.length() > 0.0:
			visual.rotation = direction.angle()
		if pierce:
			visual.scale = Vector2(1.35, 1.35)
			visual.modulate = Color(0.8, 0.95, 1.0, 1.0)
	if life <= 0.0:
		life = 2.6 if pierce else 2.0
	if owner_team == "player" and sprite_name == "arrow":
		speed = 640.0

func _physics_process(delta: float) -> void:
	if not _arc_ready:
		_arc_start = global_position
		_arc_ready = true
	_arc_t += delta
	var forward = direction * (_arc_t * speed)
	var lateral = _arc_perp * sin(_arc_t * 5.0) * arc
	global_position = _arc_start + forward + lateral
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	for body in get_overlapping_bodies():
		if owner_team == "player" and body.is_in_group("enemy"):
			if pierce:
				var id: int = body.get_instance_id()
				if hit_ids.has(id):
					continue
				hit_ids[id] = true
				body.take_damage(damage, "player")
			else:
				body.take_damage(damage, "player")
				_pop()
				return
		elif owner_team == "enemy" and body.is_in_group("player"):
			body.take_damage(damage, "enemy")
			_pop()
			return

func _pop() -> void:
	var host = get_parent()
	if host:
		Fx.burst(host, position, Color(1.0, 0.8, 0.5), 5, 80.0)
	queue_free()
