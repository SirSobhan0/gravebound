extends Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build("THE RING TAKES ANOTHER", "The Ring remains on Floor %d. The next mortal begins there." % SaveManager.ring_floor, "Kills this run: %d\nRing reached Level %d (%s)\nSouls banked: %d\nEssence kept: %d\nBoons taken: %d\nDeaths: %d  ·  Cycle: %d" % [Combat.run_kills, RunState.ring_level, RunState.form_name(), Combat.run_souls, SaveManager.essence, RunState.boons.size(), SaveManager.run_deaths, SaveManager.cycle], Color(0.55, 0.3, 0.36))

func _build(title_text: String, sub_text: String, stats_text: String, tint: Color) -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/hub_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 720)
	bg.modulate = tint
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var vig := TextureRect.new()
	vig.texture = load("res://assets/vignette.png")
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.position = Vector2.ZERO
	vig.size = Vector2(1280, 720)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)
	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/emblem.png")
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.position = Vector2(592, 90)
	emblem.size = Vector2(96, 96)
	emblem.modulate = Color(0.8, 0.6, 0.7, 1.0)
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(emblem)
	var title := Label.new()
	title.text = title_text
	title.position = Vector2(240, 210)
	title.size = Vector2(800, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(1.0, 0.7, 0.75))
	title.add_theme_color_override("font_shadow_color", Color(0.2, 0.05, 0.1, 1.0))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 4)
	add_child(title)
	var sub := Label.new()
	sub.text = sub_text
	sub.position = Vector2(240, 296)
	sub.size = Vector2(800, 32)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.8, 0.67, 0.75))
	add_child(sub)
	var stats := Label.new()
	stats.text = stats_text
	stats.position = Vector2(390, 350)
	stats.size = Vector2(500, 160)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 20)
	stats.add_theme_color_override("font_color", Color(0.9, 0.85, 1.0))
	add_child(stats)
	var btn := Button.new()
	btn.text = "Return to the Crypt"
	btn.position = Vector2(490, 520)
	btn.size = Vector2(300, 54)
	btn.add_theme_font_size_override("font_size", 22)
	btn.add_theme_color_override("font_color", Color(0.92, 0.86, 1.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.09, 0.24, 0.95)
	sb.border_color = Color(0.5, 0.36, 0.82, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate()
	sbh.bg_color = Color(0.24, 0.16, 0.4, 1.0)
	sbh.border_color = Color(0.85, 0.65, 1.0, 1.0)
	btn.add_theme_stylebox_override("hover", sbh)
	btn.add_theme_stylebox_override("focus", sbh)
	btn.pressed.connect(_on_return_pressed)
	add_child(btn)
	btn.grab_focus.call_deferred()

func _on_return_pressed() -> void:
	Sfx.play("ui", 1.0, -4.0)
	get_tree().change_scene_to_file("res://scenes/Hub.tscn")
