extends Node2D

var target = null
var velocity: Vector2 = Vector2.ZERO
var life: float = 0.45
var collecting: bool = false
var speed: float = 0.0

func _ready() -> void:
	var sprite = $Sprite
	if sprite and sprite.texture == null:
		sprite.texture = load("res://assets/soul.png")
	z_index = 18
	var ang := randf() * TAU
	velocity = Vector2(cos(ang), sin(ang)) * randf_range(50.0, 130.0)
	life = randf_range(0.22, 0.45)

func _physics_process(delta: float) -> void:
	if not collecting:
		position += velocity * delta
		velocity = velocity.lerp(Vector2.ZERO, delta * 7.0)
		life -= delta
		if life <= 0.0:
			collecting = true
			target = _find_player()
		return
	if target == null or not is_instance_valid(target):
		target = _find_player()
	if target == null:
		return
	var dir: Vector2 = (target.global_position - global_position).normalized()
	speed = minf(speed + 900.0 * delta, 720.0)
	global_position += dir * speed * delta
	if global_position.distance_to(target.global_position) < 20.0:
		Sfx.play("pickup", randf_range(0.9, 1.2), -6.0)
		Fx.burst(get_parent(), global_position, Color(0.5, 0.95, 1.0), 4, 70.0)
		queue_free()

func _find_player() -> Node:
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0]
