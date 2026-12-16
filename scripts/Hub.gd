extends Control

var menu = null
var help_menu = null
var essence_label: Label = null
var stats_label: Label = null
var ring_label: Label = null
var start_btn: Button = null
var floor1_btn: Button = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	SaveManager.essence_changed.connect(_on_essence_changed)
	if SaveManager.has_signal("cycle_changed"):
		SaveManager.cycle_changed.connect(_on_essence_changed)
	if start_btn:
		start_btn.grab_focus()

func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/hub_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 720)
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
	emblem.position = Vector2(576, 42)
	emblem.size = Vector2(128, 128)
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(emblem)
	var title := Label.new()
	title.text = "GRAVEBOUND"
	title.position = Vector2(340, 178)
	title.size = Vector2(600, 84)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 68)
	title.add_theme_color_override("font_color", Color(0.85, 0.72, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.18, 0.09, 0.36, 1.0))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 4)
	add_child(title)
	var sub := Label.new()
	sub.text = "A lich breaks out of the underworld."
	sub.position = Vector2(340, 258)
	sub.size = Vector2(600, 32)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.72, 0.68, 0.92))
	add_child(sub)
	var pill := ColorRect.new()
	pill.color = Color(0.08, 0.05, 0.14, 0.9)
	pill.position = Vector2(520, 300)
	pill.size = Vector2(240, 44)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pill)
	var gem := TextureRect.new()
	gem.texture = load("res://assets/icon_essence.png")
	gem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gem.position = Vector2(532, 306)
	gem.size = Vector2(32, 32)
	gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gem)
	essence_label = Label.new()
	essence_label.position = Vector2(572, 308)
	essence_label.size = Vector2(180, 30)
	essence_label.text = "Essence: %d" % SaveManager.essence
	essence_label.add_theme_font_size_override("font_size", 20)
	essence_label.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	add_child(essence_label)
	stats_label = Label.new()
	stats_label.position = Vector2(240, 342)
	stats_label.size = Vector2(800, 22)
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.add_theme_font_size_override("font_size", 15)
	stats_label.add_theme_color_override("font_color", Color(0.66, 0.62, 0.86))
	add_child(stats_label)
	ring_label = Label.new()
	ring_label.position = Vector2(240, 362)
	ring_label.size = Vector2(800, 24)
	ring_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ring_label.add_theme_font_size_override("font_size", 16)
	ring_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.55))
	add_child(ring_label)
	start_btn = _make_button("Start Run", Vector2(490, 388))
	start_btn.pressed.connect(_on_start_pressed)
	add_child(start_btn)
	floor1_btn = Button.new()
	floor1_btn.text = "Start from Floor 1"
	floor1_btn.position = Vector2(272, 392)
	floor1_btn.size = Vector2(200, 42)
	floor1_btn.add_theme_font_size_override("font_size", 14)
	floor1_btn.add_theme_color_override("font_color", Color(0.9, 0.84, 1.0))
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.12, 0.08, 0.2, 0.92)
	fsb.border_color = Color(0.42, 0.32, 0.62, 1.0)
	fsb.set_border_width_all(2)
	fsb.set_corner_radius_all(6)
	floor1_btn.add_theme_stylebox_override("normal", fsb)
	var fsb_h := fsb.duplicate()
	fsb_h.bg_color = Color(0.2, 0.13, 0.33, 0.98)
	fsb_h.border_color = Color(0.82, 0.62, 1.0, 1.0)
	floor1_btn.add_theme_stylebox_override("hover", fsb_h)
	floor1_btn.add_theme_stylebox_override("focus", fsb_h)
	floor1_btn.add_theme_stylebox_override("pressed", fsb_h)
	floor1_btn.pressed.connect(_on_floor1_pressed)
	add_child(floor1_btn)
	var up_btn := _make_button("Meta-Upgrades", Vector2(490, 446))
	up_btn.pressed.connect(_on_upgrades_pressed)
	add_child(up_btn)
	var help_btn := _make_button("How to Play", Vector2(490, 504))
	help_btn.pressed.connect(_on_help_pressed)
	add_child(help_btn)
	var quit_btn := _make_button("Quit", Vector2(490, 562))
	quit_btn.pressed.connect(_on_quit_pressed)
	add_child(quit_btn)
	var note := Label.new()
	note.text = "WASD / Stick move  ·  J/A attack  ·  Q E R spells  ·  SPACE/B blink  ·  F sacrifice  ·  ESC/Start pause"
	note.position = Vector2(190, 628)
	note.size = Vector2(900, 30)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.62, 0.58, 0.8, 0.95))
	add_child(note)
	var credit := Label.new()
	credit.text = "Design & code: Hermes Agent (Nous Research)  ·  Engine: Godot 4"
	credit.position = Vector2(240, 682)
	credit.size = Vector2(800, 20)
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credit.add_theme_font_size_override("font_size", 12)
	credit.add_theme_color_override("font_color", Color(0.55, 0.52, 0.72, 0.8))
	add_child(credit)
	_refresh()

func _make_button(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(300, 50)
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color(0.92, 0.86, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.09, 0.24, 0.95)
	sb.border_color = Color(0.5, 0.36, 0.82, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	var sb_h = sb.duplicate()
	sb_h.bg_color = Color(0.22, 0.14, 0.36, 0.98)
	sb_h.border_color = Color(0.82, 0.62, 1.0, 1.0)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("focus", sb_h)
	var sb_p = sb.duplicate()
	sb_p.bg_color = Color(0.1, 0.06, 0.18, 1.0)
	b.add_theme_stylebox_override("pressed", sb_p)
	return b

func _on_essence_changed(_value = null) -> void:
	_refresh()

func _refresh() -> void:
	if essence_label:
		essence_label.text = "Essence: %d" % SaveManager.essence
	if stats_label:
		stats_label.text = "Floors cleared: %d   ·   Deaths: %d   ·   Cycle %d" % [SaveManager.floors_beaten, SaveManager.run_deaths, SaveManager.cycle]
	if ring_label:
		if SaveManager.ring_floor > 1:
			ring_label.text = "The Ring rests on Floor %d — the next bearer begins there." % SaveManager.ring_floor
		else:
			ring_label.text = "The Ring rests on Floor 1 — the mouth of the crypt."
	if start_btn:
		start_btn.text = "Start Run  ·  Floor %d" % SaveManager.ring_floor
	if floor1_btn:
		floor1_btn.visible = SaveManager.ring_floor > 1

func _on_start_pressed() -> void:
	_start_run(SaveManager.ring_floor)

func _on_floor1_pressed() -> void:
	_start_run(1)

func _start_run(start_floor: int) -> void:
	Sfx.play("ui", 1.0, -4.0)
	RunState.reset()
	RunState.pending_start_floor = clampi(start_floor, 1, 3)
	RunState.boons_to_pick = 0
	RoomGenerator.next_floor_index = RunState.pending_start_floor
	RoomGenerator.next_floor_data = {}
	Combat.run_souls = 0
	Combat.run_kills = 0
	UIManager.souls = 0
	get_tree().change_scene_to_file("res://scenes/BearerSelect.tscn")

func _on_upgrades_pressed() -> void:
	Sfx.play("ui", 1.0, -4.0)
	if menu != null and is_instance_valid(menu):
		menu.queue_free()
	menu = load("res://scenes/UpgradeMenu.tscn").instantiate()
	add_child(menu)
	if menu.has_signal("closed"):
		menu.closed.connect(_on_menu_closed)

func _on_help_pressed() -> void:
	Sfx.play("ui", 1.0, -4.0)
	if help_menu != null and is_instance_valid(help_menu):
		help_menu.queue_free()
	help_menu = load("res://scenes/HelpMenu.tscn").instantiate()
	add_child(help_menu)
	if help_menu.has_signal("closed"):
		help_menu.closed.connect(_on_help_closed)

func _on_help_closed() -> void:
	if help_menu != null and is_instance_valid(help_menu):
		help_menu.queue_free()
	_refresh()
	if start_btn:
		start_btn.grab_focus.call_deferred()

func _on_menu_closed() -> void:
	if menu != null and is_instance_valid(menu):
		menu.queue_free()
	_refresh()

func _on_quit_pressed() -> void:
	get_tree().quit()
