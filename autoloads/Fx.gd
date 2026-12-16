extends Node

# Visual feedback helpers: damage numbers, particle bursts, hit flashes.

func spawn_damage(host: Node, pos: Vector2, amount: float, crit: bool = false, color: Color = Color(1, 1, 1)) -> void:
	if host == null or not is_instance_valid(host):
		return
	var label := Label.new()
	label.text = ("%d!" % int(round(amount))) if crit else str(int(round(amount)))
	label.modulate = Color(1.0, 0.85, 0.3) if crit else color
	var start: Vector2 = pos + Vector2(randf_range(-8.0, 8.0), -18.0)
	label.position = start
	label.z_index = 30
	label.add_theme_font_size_override("font_size", 22 if crit else 14)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	label.add_theme_constant_override("outline_size", 4)
	host.add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "position", start + Vector2(0.0, -30.0), 0.55)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.55)
	tw.tween_callback(label.queue_free)

func burst(host: Node, pos: Vector2, color: Color, count: int = 10, speed: float = 140.0) -> void:
	if host == null or not is_instance_valid(host):
		return
	var p := CPUParticles2D.new()
	p.position = pos
	p.z_index = 15
	p.amount = maxi(1, count)
	p.lifetime = 0.45
	p.one_shot = true
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2(0.0, 260.0)
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.2
	p.color = color
	p.texture = load("res://assets/dust.png")
	host.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

func flash(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	var sprite = node.get_node_or_null("Sprite")
	if sprite == null:
		return
	if node.has_meta("flashing"):
		return
	node.set_meta("flashing", true)
	sprite.modulate = Color(3.0, 3.0, 3.0, 1.0)
	var tw := sprite.create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.12)
	tw.tween_callback(node.remove_meta.bind("flashing"))

func soul_popup(host: Node, pos: Vector2, value: int) -> void:
	if host == null or not is_instance_valid(host):
		return
	var label := Label.new()
	label.text = "+%d" % value
	label.modulate = Color(0.72, 1.0, 0.8)
	var start: Vector2 = pos + Vector2(randf_range(-10.0, 10.0), -16.0)
	label.position = start
	label.z_index = 31
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	label.add_theme_constant_override("outline_size", 3)
	host.add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "position", start + Vector2(0.0, -34.0), 0.7)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.7)
	tw.tween_callback(label.queue_free)
