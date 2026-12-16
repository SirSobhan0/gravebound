extends Control

const SLOT_ORDER := ["bolt", "drain", "summon"]
const SLOT_TITLES := ["Q  ·  BONE BOLT", "E  ·  BLOOD RITE", "R  ·  SUMMONING"]
const SLOT_KEYS := ["Q", "E", "R"]

var option_buttons: Dictionary = {}
var first_button: Button = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_refresh_options()
	if first_button:
		first_button.grab_focus.call_deferred()

func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/hub_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 720)
	bg.modulate = Color(0.72, 0.68, 0.95, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var title := Label.new()
	title.text = "CHOOSE YOUR SPELLS"
	title.position = Vector2(340, 34)
	title.size = Vector2(600, 54)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.9, 0.8, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.1, 0.05, 0.2, 1.0))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title)
	var sub := Label.new()
	sub.text = "Bearer: %s   ·   Pick one spell for each slot." % RunState.bearer_name()
	sub.position = Vector2(240, 92)
	sub.size = Vector2(800, 28)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.72, 0.68, 0.9))
	add_child(sub)

	for col in range(SLOT_ORDER.size()):
		var slot: String = SLOT_ORDER[col]
		var col_x: float = 80.0 + float(col) * 380.0
		var header := Label.new()
		header.text = SLOT_TITLES[col]
		header.position = Vector2(col_x, 138)
		header.size = Vector2(360, 30)
		header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		header.add_theme_font_size_override("font_size", 19)
		header.add_theme_color_override("font_color", Color(0.85, 0.78, 1.0))
		add_child(header)
		var opts: Dictionary = RunState.spell_options(slot)
		option_buttons[slot] = {}
		var row := 0
		for id in opts.keys():
			var data: Dictionary = opts[id]
			var btn := Button.new()
			btn.position = Vector2(col_x, 180.0 + float(row) * 132.0)
			btn.size = Vector2(360.0, 118.0)
			btn.focus_mode = Control.FOCUS_ALL
			btn.pressed.connect(_select.bind(slot, str(id)))
			add_child(btn)
			var name_label := Label.new()
			name_label.text = str(data.get("name", id))
			name_label.position = Vector2(16, 8)
			name_label.size = Vector2(328, 28)
			name_label.add_theme_font_size_override("font_size", 21)
			name_label.add_theme_color_override("font_color", Color(0.97, 0.9, 1.0))
			name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(name_label)
			var desc_label := Label.new()
			desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_label.text = str(data.get("desc", ""))
			desc_label.position = Vector2(16, 38)
			desc_label.size = Vector2(328, 42)
			desc_label.add_theme_font_size_override("font_size", 14)
			desc_label.add_theme_color_override("font_color", Color(0.76, 0.73, 0.92))
			desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(desc_label)
			var cd_label := Label.new()
			cd_label.text = "Cooldown %.1fs" % float(data.get("cd", 0.0))
			cd_label.position = Vector2(16, 86)
			cd_label.size = Vector2(328, 22)
			cd_label.add_theme_font_size_override("font_size", 12)
			cd_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.9))
			cd_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(cd_label)
			option_buttons[slot][str(id)] = btn
			if row == 0 and col == 0:
				first_button = btn
			row += 1

	var confirm := Button.new()
	confirm.text = "ENTER THE MAZE"
	confirm.position = Vector2(490, 606)
	confirm.size = Vector2(300, 54)
	confirm.add_theme_font_size_override("font_size", 23)
	confirm.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.18, 0.11, 0.3, 0.98)
	csb.border_color = Color(0.62, 0.44, 0.92, 1.0)
	csb.set_border_width_all(2)
	csb.set_corner_radius_all(7)
	confirm.add_theme_stylebox_override("normal", csb)
	var csbh := csb.duplicate()
	csbh.bg_color = Color(0.28, 0.18, 0.45, 1.0)
	csbh.border_color = Color(0.9, 0.7, 1.0, 1.0)
	confirm.add_theme_stylebox_override("hover", csbh)
	confirm.add_theme_stylebox_override("focus", csbh)
	confirm.add_theme_stylebox_override("pressed", csbh)
	confirm.pressed.connect(_on_confirm)
	add_child(confirm)

func _style_option(btn: Button, selected: bool) -> void:
	var sb := StyleBoxFlat.new()
	if selected:
		sb.bg_color = Color(0.24, 0.16, 0.4, 1.0)
		sb.border_color = Color(0.95, 0.8, 1.0, 1.0)
	else:
		sb.bg_color = Color(0.13, 0.09, 0.21, 0.96)
		sb.border_color = Color(0.42, 0.32, 0.62, 1.0)
	sb.set_border_width_all(3 if selected else 2)
	sb.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	var sbh := sb.duplicate()
	sbh.border_color = Color(0.88, 0.72, 1.0, 1.0)
	sbh.bg_color = Color(0.2, 0.13, 0.33, 1.0)
	btn.add_theme_stylebox_override("hover", sbh)
	btn.add_theme_stylebox_override("focus", sbh)

func _refresh_options() -> void:
	for slot in SLOT_ORDER:
		if not option_buttons.has(slot):
			continue
		var chosen: String = RunState.spell_id(slot)
		var map: Dictionary = option_buttons[slot]
		for id in map.keys():
			_style_option(map[id], str(id) == chosen)

func _select(slot: String, id: String) -> void:
	if RunState.set_spell(slot, id):
		Sfx.play("ui", 1.0, -4.0)
	_refresh_options()

func _start_floor() -> int:
	var start_floor: int = clampi(RunState.pending_start_floor, 1, 3)
	RunState.boons_to_pick = maxi(0, start_floor - 1)
	RoomGenerator.next_floor_index = start_floor
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(start_floor, int(Time.get_unix_time_from_system()))
	return start_floor

func _on_confirm() -> void:
	Sfx.play("ui", 1.0, -4.0)
	var start_floor: int = _start_floor()
	if start_floor > 1:
		get_tree().change_scene_to_file("res://scenes/BoonSelect.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/Floor.tscn")
