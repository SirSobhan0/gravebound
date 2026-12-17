extends Control

# Between-floor boon choice: three rarity-weighted cards that stack up to each
# boon's limit. Reroll costs souls. The Ring's memory can grant extra picks
# when a run begins deep in the dungeon.

const REROLL_COST := 15
const CARD_W := 320.0

var choices: Array[String] = []
var cards: Array = []
var reroll_btn: Button = null
var sub_label: Label = null
var title_label: Label = null
var overlay_mode: bool = false
var done_emitted: bool = false

signal done

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if overlay_mode:
		process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_roll_choices()

func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/hub_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 720)
	bg.modulate = Color(0.8, 0.7, 0.95, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	title_label = Label.new()
	title_label.text = "THE RING GRANTS A BOON" if overlay_mode else "CHOOSE A BOON"
	title_label.position = Vector2(340, 70)
	title_label.size = Vector2(600, 60)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 44)
	title_label.add_theme_color_override("font_color", Color(0.9, 0.8, 1.0))
	title_label.add_theme_color_override("font_shadow_color", Color(0.1, 0.05, 0.2, 1.0))
	title_label.add_theme_constant_override("shadow_offset_x", 3)
	title_label.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title_label)
	sub_label = Label.new()
	sub_label.position = Vector2(240, 134)
	sub_label.size = Vector2(800, 30)
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.add_theme_font_size_override("font_size", 17)
	sub_label.add_theme_color_override("font_color", Color(0.72, 0.68, 0.9))
	add_child(sub_label)
	reroll_btn = Button.new()
	reroll_btn.position = Vector2(490, 580)
	reroll_btn.size = Vector2(300, 44)
	reroll_btn.add_theme_font_size_override("font_size", 17)
	reroll_btn.add_theme_color_override("font_color", Color(0.92, 0.86, 1.0))
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.13, 0.09, 0.22, 0.96)
	bsb.border_color = Color(0.45, 0.34, 0.7, 1.0)
	bsb.set_border_width_all(2)
	bsb.set_corner_radius_all(6)
	reroll_btn.add_theme_stylebox_override("normal", bsb)
	var bsbh := bsb.duplicate()
	bsbh.bg_color = Color(0.24, 0.16, 0.4, 1.0)
	bsbh.border_color = Color(0.85, 0.65, 1.0, 1.0)
	reroll_btn.add_theme_stylebox_override("hover", bsbh)
	reroll_btn.add_theme_stylebox_override("focus", bsbh)
	reroll_btn.add_theme_stylebox_override("pressed", bsbh)
	reroll_btn.add_theme_stylebox_override("disabled", bsb)
	reroll_btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.48, 0.62))
	reroll_btn.pressed.connect(_reroll)
	add_child(reroll_btn)

func _roll_choices() -> void:
	for c in cards:
		if is_instance_valid(c):
			remove_child(c)
			c.queue_free()
	cards.clear()
	choices.clear()
	var picks: Array = RunState.roll_boon_choices(3)
	for id in picks:
		choices.append(str(id))
	_refresh_texts()
	if choices.is_empty():
		var none := Label.new()
		none.text = "No boons remain. Descend."
		none.position = Vector2(340, 320)
		none.size = Vector2(600, 40)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.add_theme_font_size_override("font_size", 24)
		add_child(none)
		cards.append(none)
		var go := Button.new()
		go.text = "Descend"
		go.position = Vector2(490, 400)
		go.size = Vector2(300, 54)
		go.pressed.connect(_descend)
		add_child(go)
		cards.append(go)
	else:
		for i in range(choices.size()):
			_make_card(i, choices[i])

func _refresh_texts() -> void:
	if sub_label:
		if overlay_mode:
			sub_label.text = "Ring Level %d — choose a boon.   (press 1, 2 or 3  ·  R reroll)" % RunState.ring_level
		elif RunState.boons_to_pick > 0:
			var remaining: int = maxi(1, RunState.boons_to_pick)
			sub_label.text = "The Ring remembers — %d boon pick%s left. Choose one.   (press 1, 2 or 3)" % [remaining, "" if remaining == 1 else "s"]
		else:
			sub_label.text = "The crypt offers three gifts. Choose one.   (press 1, 2 or 3  ·  R reroll)"
	if reroll_btn:
		reroll_btn.text = "Reroll  ·  %d souls" % REROLL_COST
		reroll_btn.disabled = Combat.run_souls < REROLL_COST or choices.is_empty()

func _make_card(index: int, id: String) -> void:
	var x: float = 130.0 + float(index) * 355.0
	var rarity: String = RunState.boon_rarity(id)
	var rcolor: Color = RunState.boon_color(id)
	var card := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.06, 0.15, 0.98)
	sb.border_color = rcolor
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", sb)
	card.position = Vector2(x, 186)
	card.size = Vector2(CARD_W, 370)
	add_child(card)
	cards.append(card)
	var key := Label.new()
	key.text = "[%d]" % (index + 1)
	key.position = Vector2(18, 12)
	key.add_theme_font_size_override("font_size", 18)
	key.add_theme_color_override("font_color", Color(0.7, 0.65, 0.9))
	card.add_child(key)
	var rarity_label := Label.new()
	rarity_label.text = rarity.to_upper()
	rarity_label.position = Vector2(150, 14)
	rarity_label.size = Vector2(152, 20)
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rarity_label.add_theme_font_size_override("font_size", 13)
	rarity_label.add_theme_color_override("font_color", rcolor)
	card.add_child(rarity_label)
	var name_label := Label.new()
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text = RunState.boon_name(id)
	name_label.position = Vector2(18, 42)
	name_label.size = Vector2(284, 64)
	name_label.add_theme_font_size_override("font_size", 26)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.85, 1.0))
	card.add_child(name_label)
	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = RunState.boon_desc(id)
	desc.position = Vector2(18, 112)
	desc.size = Vector2(284, 96)
	desc.add_theme_font_size_override("font_size", 17)
	desc.add_theme_color_override("font_color", Color(0.75, 0.72, 0.9))
	card.add_child(desc)
	var stacks: int = RunState.boon_stacks(id)
	var stack_label := Label.new()
	if stacks > 0:
		stack_label.text = "Stacks: %d / %d" % [stacks, RunState.boon_max(id)]
	else:
		stack_label.text = "New  ·  max %d stack%s" % [RunState.boon_max(id), "" if RunState.boon_max(id) == 1 else "s"]
	stack_label.position = Vector2(18, 218)
	stack_label.size = Vector2(284, 22)
	stack_label.add_theme_font_size_override("font_size", 14)
	stack_label.add_theme_color_override("font_color", Color(0.65, 0.72, 0.85))
	card.add_child(stack_label)
	var btn := Button.new()
	btn.text = "Take" if stacks == 0 else "Take  (+1 stack)"
	btn.position = Vector2(18, 296)
	btn.size = Vector2(284, 50)
	btn.add_theme_font_size_override("font_size", 19)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.16, 0.1, 0.28, 0.98)
	bsb.border_color = rcolor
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
	if index < 0 or index >= choices.size():
		return
	if not RunState.add_boon(choices[index]):
		return
	Sfx.play("pickup", 1.0, -2.0)
	if overlay_mode:
		RunState.pending_boon_picks = maxi(0, RunState.pending_boon_picks - 1)
		if not done_emitted:
			done_emitted = true
			done.emit()
		queue_free()
		return
	if RunState.boons_to_pick > 0:
		RunState.boons_to_pick -= 1
		if RunState.boons_to_pick > 0:
			get_tree().reload_current_scene()
			return
	_descend()

func _reroll() -> void:
	if Combat.run_souls < REROLL_COST:
		return
	Combat.run_souls -= REROLL_COST
	UIManager.souls = maxi(0, UIManager.souls - REROLL_COST)
	Sfx.play("ui", 1.0, -4.0)
	if overlay_mode:
		_roll_choices()
		return
	get_tree().reload_current_scene()

func _descend() -> void:
	get_tree().change_scene_to_file("res://scenes/Floor.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			_pick(0)
		elif event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			_pick(1)
		elif event.keycode == KEY_3 or event.keycode == KEY_KP_3:
			_pick(2)
		elif event.keycode == KEY_R:
			_reroll()
