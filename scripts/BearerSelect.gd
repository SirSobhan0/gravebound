extends Control

# The Ring chooses. A random mortal finds it; the player sees who they are and
# what branch of power the Ring first offers, then descends.

var buttons: Array = []
var bearer_id: String = "lich"
var start_btn: Button = null
var begun: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bearer_id = RunState.roll_bearer()
	RunState.set_bearer(bearer_id)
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
	dim.color = Color(0, 0, 0, 0.58)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title := Label.new()
	title.text = "THE RING CHOOSES"
	title.position = Vector2(290, 40)
	title.size = Vector2(700, 58)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.9, 0.8, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.1, 0.05, 0.2, 1.0))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title)

	var name_label := Label.new()
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text = RunState.bearer_name()
	name_label.position = Vector2(290, 112)
	name_label.size = Vector2(700, 46)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 34)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.86, 1.0))
	add_child(name_label)

	var data: Dictionary = RunState.bearer_data()
	var title_label := Label.new()
	title_label.text = str(data.get("title", ""))
	title_label.position = Vector2(290, 158)
	title_label.size = Vector2(700, 24)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", Color(0.72, 0.66, 0.92))
	add_child(title_label)

	var card := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.06, 0.15, 0.97)
	sb.border_color = Color(0.55, 0.42, 0.88, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card.add_theme_stylebox_override("panel", sb)
	card.position = Vector2(425, 190)
	card.size = Vector2(430, 390)
	add_child(card)

	var sprite := TextureRect.new()
	sprite.texture = load(RunState.bearer_sprite())
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.position = Vector2(26, 22)
	sprite.size = Vector2(96, 96)
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(sprite)

	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = str(data.get("desc", ""))
	desc.position = Vector2(136, 24)
	desc.size = Vector2(268, 104)
	desc.add_theme_font_size_override("font_size", 15)
	desc.add_theme_color_override("font_color", Color(0.8, 0.77, 0.94))
	card.add_child(desc)

	var stats := Label.new()
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.text = _stats_text(data)
	stats.position = Vector2(26, 132)
	stats.size = Vector2(378, 92)
	stats.add_theme_font_size_override("font_size", 13)
	stats.add_theme_color_override("font_color", Color(0.66, 0.72, 0.88))
	card.add_child(stats)

	var start_skill: String = str(data.get("start_skill", "bone_bolt"))
	var skill_label := Label.new()
	skill_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_label.text = "Starting skill — %s (%s)\n%s" % [RunState.skill_name(start_skill), RunState.school_name(), RunState.skill_desc(start_skill)]
	skill_label.position = Vector2(26, 228)
	skill_label.size = Vector2(378, 88)
	skill_label.add_theme_font_size_override("font_size", 14)
	skill_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	card.add_child(skill_label)

	start_btn = Button.new()
	start_btn.text = "Wear the Ring"
	start_btn.position = Vector2(55, 322)
	start_btn.size = Vector2(320, 46)
	start_btn.add_theme_font_size_override("font_size", 22)
	start_btn.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.16, 0.1, 0.28, 0.98)
	bsb.border_color = Color(0.62, 0.44, 0.92, 1.0)
	bsb.set_border_width_all(2)
	bsb.set_corner_radius_all(7)
	start_btn.add_theme_stylebox_override("normal", bsb)
	var bsbh := bsb.duplicate()
	bsbh.bg_color = Color(0.26, 0.17, 0.42, 1.0)
	bsbh.border_color = Color(0.95, 0.8, 1.0, 1.0)
	start_btn.add_theme_stylebox_override("hover", bsbh)
	start_btn.add_theme_stylebox_override("focus", bsbh)
	start_btn.add_theme_stylebox_override("pressed", bsbh)
	start_btn.pressed.connect(_begin)
	card.add_child(start_btn)
	buttons.append(start_btn)
	start_btn.grab_focus.call_deferred()

	var note := Label.new()
	note.text = "12 mortals can find the Ring. A mortal's born skill slots are a hard limit the Ring cannot raise — depth and mutation decide how many. Lower floors bring no companions; deeper ones bring larger parties."
	note.position = Vector2(240, 656)
	note.size = Vector2(800, 24)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.62, 0.58, 0.8, 0.95))
	add_child(note)

func _stats_text(data: Dictionary) -> String:
	var hp: float = 100.0 + float(data.get("hp", 0.0))
	var atk: float = 20.0 + float(data.get("attack", 0.0))
	var lines: Array[String] = []
	lines.append("HP %d  ·  Attack %d  ·  Skill power %+d%%" % [int(round(hp)), int(round(atk)), int(round((float(data.get("spell", 1.0)) - 1.0) * 100.0))])
	var move_pct: int = int(round((float(data.get("move", 1.0)) - 1.0) * 100.0))
	var crit_pct: int = int(round(float(data.get("crit", 0.0)) * 100.0))
	var cdr_pct: int = int(round((1.0 - float(data.get("attack_cd", 1.0))) * 100.0))
	var dr_pct: int = int(round((1.0 - float(data.get("damage_taken", 1.0))) * 100.0))
	if move_pct != 0:
		lines.append("Move %+d%%  ·  Attack speed %+d%%  ·  Crit %+d%%" % [move_pct, cdr_pct, crit_pct])
	elif crit_pct != 0 or cdr_pct != 0:
		lines.append("Attack speed %+d%%  ·  Crit %+d%%" % [cdr_pct, crit_pct])
	if dr_pct != 0:
		lines.append("Damage taken %+d%%" % (-dr_pct))
	if lines.size() == 1:
		lines.append("No weakness, no gift.")
	var slot_line: String = "Skill slots %d born" % RunState.born_slots
	if RunState.is_mutated():
		slot_line += "  ·  MUTATION +%d" % RunState.slot_bonus
	slot_line += "  ·  begins with %d skill%s" % [RunState.skills.size(), "" if RunState.skills.size() == 1 else "s"]
	lines.append(slot_line)
	var party_n: int = RunState.party_size_for_floor(RunState.pending_start_floor) + int(data.get("party", 0))
	lines.append("Companions at Floor %d: %d" % [RunState.pending_start_floor, party_n])
	return "\n".join(lines)

func _begin() -> void:
	if begun:
		return
	begun = true
	Sfx.play("pickup", 1.0, -2.0)
	RunState.build_party(RunState.pending_start_floor)
	RoomGenerator.next_floor_index = clampi(RunState.pending_start_floor, 1, RoomGenerator.FLOOR_COUNT)
	RoomGenerator.next_floor_data = {}
	Combat.run_souls = 0
	Combat.run_kills = 0
	UIManager.souls = 0
	get_tree().change_scene_to_file("res://scenes/Floor.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_begin()
