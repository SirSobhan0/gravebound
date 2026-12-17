extends Node2D

# Lingering censer smoke: a soft green cloud that ticks damage on anything that
# stands in it. Dropped by Censer Wraiths; fades after a few seconds.

var radius: float = 64.0
var damage_per_tick: float = 4.0
var life: float = 4.5
var tick_timer: float = 0.25
var cloud: Sprite2D = null
var age: float = 0.0

func setup(r: float, dmg: float, duration: float) -> void:
	radius = r
	damage_per_tick = dmg
	life = duration

func _ready() -> void:
	add_to_group("hazard")
	cloud = Sprite2D.new()
	cloud.texture = load("res://assets/glow.png")
	cloud.scale = Vector2(radius / 24.0, radius / 30.0)
	cloud.modulate = Color(0.45, 0.9, 0.45, 0.32)
	cloud.z_index = 2
	add_child(cloud)

func _process(delta: float) -> void:
	age += delta
	life -= delta
	tick_timer -= delta
	if cloud:
		var fade: float = clampf(life / 1.2, 0.0, 1.0)
		cloud.modulate.a = 0.3 * fade * (0.8 + 0.2 * sin(age * 9.0))
		cloud.scale = Vector2(radius / 24.0, radius / 30.0) * (0.9 + 0.1 * sin(age * 5.0))
	if tick_timer <= 0.0:
		tick_timer = 0.6
		for p in get_tree().get_nodes_in_group("player"):
			if p != null and is_instance_valid(p) and global_position.distance_to(p.global_position) < radius:
				if p.has_method("take_damage"):
					p.take_damage(damage_per_tick, "enemy")
	if life <= 0.0:
		queue_free()
