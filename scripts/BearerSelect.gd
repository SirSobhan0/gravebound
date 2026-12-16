extends Control

# Run-start bearer (class) choice. Four cards; each bearer reshapes the lich's
# baseline stats and playstyle. Pick with click, keyboard 1-4, or gamepad.

var buttons: Array = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()

func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/hub_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 720)
	bg.modulate = Color(0.78, 0.7, 0.98, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var title := Label.new()
	title.text = "CHOOSE YOUR BEARER"
	title.position = Vector2(290, 48)
	title.size = Vector2(700, 58)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.9, 0.8, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.1, 0.05, 0.2, 1.0))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title)
	var sub := Label.new()
	sub.text = "The Ring chooses whom it will wear. Each bearer fights differently.   (press 1, 2, 3 or 4)"
	sub.position = Vector2(240, 112)
	sub.size = Vector2(800, 28)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.72, 0.68, 0.9))
	add_child(sub)
	for i in range(RunState.BEARER_ORDER.size()):
		_make_card(i, str(RunState.BEARER_ORDER[i]))
	var note := Label.new()
	note.text = "Bearer bonuses persist for the whole run. Boons stack in the dungeon up to their limits."
	note.position = Vector2(240, 668)
	note.size = Vector2(800, 24)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.62, 0.58, 0.8, 0.95))
	add_child(note)

func _make_card(index: int, id: String) -> void:
	var data: Dictionary = RunState.BEARERS.get(id, {})
	var x: float = 50.0 + float(index) * 300.0
	var card := Panel.new()
	var sb := StyleBoxFlat.new()
	var tint := Color(0.55, 0.42, 0.88, 1.0)
	if id == "knight":
		tint = Color(0.7, 0.62, 0.45, 1.0)
	elif id == "pyromancer":
		tint = Color(0.9, 0.45, 0.35, 1.0)
	elif id == "rogue":
		tint = Color(0.45, 0.82, 0.7, 1.0)
	sb.bg_color = Color(0.09, 0.06, 0.15, 0.97)
	sb.border_color = tint
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", sb)
	card.position = Vector2(x, 160)
	card.size = Vector2(280, 470)
	add_child(card)
	var key := Label.new()
	key.text = "[%d]" % (index + 1)
	key.position = Vector2(16, 12)
	key.add_theme_font_size_override("font_size", 17)
	key.add_theme_color_override("font_color", Color(0.7, 0.65, 0.9))
	card.add_child(key)
	var name_label := Label.new()
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text = str(data.get("name", id))
	name_label.position = Vector2(16, 40)
	name_label.size = Vector2(248, 56)
	name_label.add_theme_font_size_override("font_size", 25)
	name_label.add_theme_color_override("font_color", Color(0.96, 0.88, 1.0))
	card.add_child(name_label)
	var title_label := Label.new()
	title_label.text = str(data.get("title", ""))
	title_label.position = Vector2(16, 98)
	title_label.size = Vector2(248, 24)
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", tint)
	card.add_child(title_label)
	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = str(data.get("desc", ""))
	desc.position = Vector2(16, 134)
	desc.size = Vector2(248, 150)
	desc.add_theme_font_size_override("font_size", 15)
	desc.add_theme_color_override("font_color", Color(0.78, 0.74, 0.92))
	card.add_child(desc)
	var stats := Label.new()
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.text = _stats_text(data)
	stats.position = Vector2(16, 286)
	stats.size = Vector2(248, 100)
	stats.add_theme_font_size_override("font_size", 13)
	stats.add_theme_color_override("font_color", Color(0.66, 0.7, 0.86))
	card.add_child(stats)
	var btn := Button.new()
	btn.text = "Wear the Ring"
	btn.position = Vector2(16, 400)
	btn.size = Vector2(248, 50)
	btn.add_theme_font_size_override("font_size", 18)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.16, 0.1, 0.28, 0.98)
	bsb.border_color = tint
	bsb.set_border_width_all(2)
	bsb.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", bsb)
	var bsbh := bsb.duplicate()
	bsbh.bg_color = Color(0.26, 0.17, 0.42, 1.0)
	bsbh.border_color = Color(0.95, 0.8, 1.0, 1.0)
	btn.add_theme_stylebox_override("hover", bsbh)
	btn.add_theme_stylebox_override("focus", bsbh)
	btn.add_theme_stylebox_override("pressed", bsbh)
	btn.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))
	btn.pressed.connect(_pick.bind(id))
	card.add_child(btn)
	buttons.append(btn)
	if index == 0:
		btn.grab_focus.call_deferred()

func _stats_text(data: Dictionary) -> String:
	var hp: float = 100.0 + float(data.get("hp", 0.0))
	var atk: float = 20.0 + float(data.get("attack", 0.0))
	var lines: Array[String] = []
	lines.append("HP %d  ·  Attack %d" % [int(round(hp)), int(round(atk))])
	var move_pct: int = int(round((float(data.get("move", 1.0)) - 1.0) * 100.0))
	var spell_pct: int = int(round((float(data.get("spell", 1.0)) - 1.0) * 100.0))
	var crit_pct: int = int(round(float(data.get("crit", 0.0)) * 100.0))
	var cdr_pct: int = int(round((1.0 - float(data.get("attack_cd", 1.0))) * 100.0))
	var blink_pct: int = int(round((float(data.get("blink", 1.0)) - 1.0) * 100.0))
	var dr_pct: int = int(round((1.0 - float(data.get("damage_taken", 1.0))) * 100.0))
	if move_pct != 0:
		lines.append("Move speed %+d%%" % move_pct)
	if spell_pct != 0:
		lines.append("Spell damage %+d%%" % spell_pct)
	if crit_pct != 0:
		lines.append("Crit chance %+d%%" % crit_pct)
	if cdr_pct != 0:
		lines.append("Attack speed %+d%%" % cdr_pct)
	if blink_pct != 0:
		lines.append("Blink damage %+d%%" % blink_pct)
	if dr_pct != 0:
		lines.append("Damage taken %+d%%" % (-dr_pct))
	if lines.size() == 1:
		lines.append("No weakness, no gift.")
	return "\n".join(lines)

func _pick(id: String) -> void:
	if not RunState.set_bearer(id):
		return
	Sfx.play("pickup", 1.0, -2.0)
	get_tree().change_scene_to_file("res://scenes/SpellSelect.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var idx := -1
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			idx = 0
		elif event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			idx = 1
		elif event.keycode == KEY_3 or event.keycode == KEY_KP_3:
			idx = 2
		elif event.keycode == KEY_4 or event.keycode == KEY_KP_4:
			idx = 3
		if idx >= 0 and idx < RunState.BEARER_ORDER.size():
			_pick(str(RunState.BEARER_ORDER[idx]))
