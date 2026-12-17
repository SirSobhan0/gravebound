extends Control

# The Ring's skill draft. A mortal only knows one skill; each Ring level that
# opens a new slot offers three branches of their starting skill's school.
# Shown as a pause overlay by Floor (overlay_mode) and usable standalone.

signal done

var overlay_mode: bool = true
var choices: Array[String] = []
var cards: Array = []
var title_label: Label = null
var sub_label: Label = null
var done_once: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_roll()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.06, 0.86)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	title_label = Label.new()
	title_label.text = "THE RING REMEMBERS A SKILL"
	title_label.position = Vector2(240, 54)
	title_label.size = Vector2(800, 56)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 38)
	title_label.add_theme_color_override("font_color", Color(0.9, 0.8, 1.0))
	title_label.add_theme_color_override("font_shadow_color", Color(0.1, 0.05, 0.2, 1.0))
	title_label.add_theme_constant_override("shadow_offset_x", 3)
	title_label.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title_label)
	sub_label = Label.new()
	sub_label.position = Vector2(240, 116)
	sub_label.size = Vector2(800, 30)
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.add_theme_font_size_override("font_size", 17)
	sub_label.add_theme_color_override("font_color", Color(0.72, 0.68, 0.9))
	sub_label.text = "Bearer: %s   ·   %s branch   ·   slots %d / %d%s" % [
		RunState.bearer_name(),
		RunState.school_name(),
		RunState.skills.size(),
		RunState.skill_slot_count(),
		"   ·   MUTATED" if RunState.is_mutated() else "",
	]
	add_child(sub_label)

func _roll() -> void:
	choices.clear()
	var picks: Array = RunState.roll_skill_choices(3)
	for id in picks:
		choices.append(str(id))
	if choices.is_empty():
		_finish()
		return
	for i in range(choices.size()):
		_make_card(i, choices[i])

func _make_card(index: int, id: String) -> void:
	var data: Dictionary = RunState.skill_data(id)
	var upgrading: bool = RunState.knows_skill(id)
	var current_lv: int = RunState.skill_level(id)
	var x: float = 70.0 + float(index) * 380.0
	var card := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.06, 0.15, 0.98)
	sb.border_color = Color(0.55, 0.42, 0.88, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card.add_theme_stylebox_override("panel", sb)
	card.position = Vector2(x, 170)
	card.size = Vector2(360, 380)
	add_child(card)
	cards.append(card)

	var key := Label.new()
	key.text = "[%d]" % (index + 1)
	key.position = Vector2(16, 12)
	key.add_theme_font_size_override("font_size", 16)
	key.add_theme_color_override("font_color", Color(0.7, 0.65, 0.9))
	card.add_child(key)

	var icon := TextureRect.new()
	var icon_path: String = RunState.skill_icon(id)
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(132, 44)
	icon.size = Vector2(96, 96)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(icon)

	var name_label := Label.new()
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text = RunState.skill_name(id) + (("  Lv%d" % current_lv) if upgrading else "")
	name_label.position = Vector2(16, 150)
	name_label.size = Vector2(328, 56)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", Color(0.97, 0.9, 1.0))
	card.add_child(name_label)

	var school_label := Label.new()
	school_label.text = "%s  ·  %.1fs cooldown" % [RunState.school_name(str(data.get("school", ""))), RunState.skill_cd_now(id)]
	if upgrading:
		school_label.text = "REFINE  ·  Lv%d -> Lv%d  ·  +30%% power, -8%% cooldown" % [current_lv, current_lv + 1]
	school_label.position = Vector2(16, 208)
	school_label.size = Vector2(328, 20)
	school_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	school_label.add_theme_font_size_override("font_size", 13)
	school_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.9))
	card.add_child(school_label)

	var desc_label := Label.new()
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.text = RunState.skill_desc(id)
	desc_label.position = Vector2(22, 234)
	desc_label.size = Vector2(316, 80)
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.add_theme_font_size_override("font_size", 15)
	desc_label.add_theme_color_override("font_color", Color(0.78, 0.75, 0.92))
	card.add_child(desc_label)

	var btn := Button.new()
	btn.text = "Upgrade" if upgrading else "Learn"
	btn.position = Vector2(20, 318)
	btn.size = Vector2(320, 48)
	btn.add_theme_font_size_override("font_size", 19)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.16, 0.1, 0.28, 0.98)
	bsb.border_color = Color(0.62, 0.44, 0.92, 1.0)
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
	btn.pressed.connect(_pick.bind(index))
	card.add_child(btn)
	if index == 0:
		btn.grab_focus.call_deferred()

func _pick(index: int) -> void:
	if done_once or index < 0 or index >= choices.size():
		return
	if not RunState.learn_skill(choices[index]):
		return
	RunState.pending_skill_picks = maxi(0, RunState.pending_skill_picks - 1)
	Sfx.play("pickup", 1.0, -2.0)
	_finish()
func _finish() -> void:
	if done_once:
		return
	done_once = true
	done.emit()
	if overlay_mode:
		queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if done_once:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			_pick(0)
		elif event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			_pick(1)
		elif event.keycode == KEY_3 or event.keycode == KEY_KP_3:
			_pick(2)
