extends Control

signal closed

var essence_label: Label = null
var rows: Array = []
var back_btn: Button = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_refresh()
	if back_btn:
		back_btn.grab_focus()
	SaveManager.essence_changed.connect(_on_essence_changed)

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.8)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var panel := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.05, 0.12, 1.0)
	sb.border_color = Color(0.42, 0.3, 0.68, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(280, 40)
	panel.size = Vector2(720, 640)
	add_child(panel)
	var title := Label.new()
	title.text = "META-UPGRADES"
	title.position = Vector2(24, 14)
	title.size = Vector2(400, 40)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.88, 0.78, 1.0))
	panel.add_child(title)
	essence_label = Label.new()
	essence_label.position = Vector2(420, 22)
	essence_label.size = Vector2(276, 28)
	essence_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	essence_label.text = "Essence: %d" % SaveManager.essence
	essence_label.add_theme_font_size_override("font_size", 18)
	essence_label.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	panel.add_child(essence_label)
	for i in range(8):
		_add_row(panel, i)
	back_btn = Button.new()
	back_btn.text = "Back"
	back_btn.position = Vector2(24, 572)
	back_btn.size = Vector2(140, 44)
	back_btn.add_theme_font_size_override("font_size", 18)
	_style_button(back_btn)
	back_btn.pressed.connect(_on_back_pressed)
	panel.add_child(back_btn)
	var note := Label.new()
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.text = "Each upgrade can be bought up to 5 times. Essence is banked from souls at the end of every floor."
	note.position = Vector2(178, 572)
	note.size = Vector2(522, 44)
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.62, 0.58, 0.82))
	panel.add_child(note)

func _add_row(panel: Panel, i: int) -> void:
	var y: float = 64.0 + float(i) * 62.0
	var name_label := Label.new()
	name_label.text = SaveManager.upgrade_name(i)
	name_label.position = Vector2(28, y)
	name_label.size = Vector2(224, 24)
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_color_override("font_color", Color(0.92, 0.9, 1.0))
	panel.add_child(name_label)
	var desc := Label.new()
	desc.position = Vector2(250, y + 2)
	desc.size = Vector2(316, 24)
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", Color(0.66, 0.62, 0.84))
	panel.add_child(desc)
	var buy := Button.new()
	buy.position = Vector2(572, y - 6)
	buy.size = Vector2(120, 40)
	buy.add_theme_font_size_override("font_size", 15)
	_style_button(buy)
	buy.pressed.connect(_buy.bind(i))
	panel.add_child(buy)
	rows.append({"name": name_label, "desc": desc, "btn": buy, "index": i})

func _style_button(b: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.15, 0.1, 0.26, 0.98)
	sb.border_color = Color(0.5, 0.36, 0.82, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate()
	sbh.bg_color = Color(0.25, 0.16, 0.4, 1.0)
	sbh.border_color = Color(0.85, 0.65, 1.0, 1.0)
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("focus", sbh)
	b.add_theme_stylebox_override("pressed", sbh)
	b.add_theme_stylebox_override("disabled", sb)
	b.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))

func _refresh() -> void:
	if essence_label:
		essence_label.text = "Essence: %d" % SaveManager.essence
	for row in rows:
		var i: int = int(row["index"])
		var cur: String = SaveManager.upgrade_current(i)
		var lv: int = SaveManager.upgrade_level(i)
		var lv_max: int = SaveManager.upgrade_max_level(i)
		row["name"].text = "%s  Lv %d/%d" % [SaveManager.upgrade_name(i), lv, lv_max]
		row["desc"].text = "%s  ·  Now: %s" % [SaveManager.upgrade_desc(i), cur]
		var btn: Button = row["btn"]
		if SaveManager.is_upgrade_maxed(i):
			btn.text = "MAX"
			btn.disabled = true
		else:
			btn.text = "%d" % SaveManager.upgrade_cost(i)
			btn.disabled = not SaveManager.can_upgrade(i)

func _buy(i: int) -> void:
	if SaveManager.apply_upgrade(i):
		Sfx.play("pickup", 1.0, -4.0)
	_refresh()

func _on_essence_changed(_value: int) -> void:
	_refresh()

func _on_back_pressed() -> void:
	Sfx.play("ui", 1.0, -4.0)
	closed.emit()
