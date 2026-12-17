extends Control

signal pause_pressed

var health_label: Label = null
var health_bg: ColorRect = null
var health_fill: ColorRect = null
var souls_label: Label = null
var floor_label: Label = null
var ring_label: Label = null
var ring_bg: ColorRect = null
var ring_fill: ColorRect = null
var boons_label: Label = null
var items_label: Label = null
var boss_bg: ColorRect = null
var boss_fill: ColorRect = null
var boss_name_label: Label = null
var flash_label: Label = null
var flash_timer: float = 0.0
var hurt_overlay: ColorRect = null
var minimap = null
var minimap_bg: ColorRect = null
var pause_button: Button = null
var ability_overlays: Array = []
var ability_labels: Array = []
var ability_icons: Array = []
var ability_keys: Array[String] = ["Q", "E", "R", "T", "C", "V", "SP"]
var ability_level_labels: Array = []
var ability_rows: Array = []
var blink_slot_pos: int = 6
var shown_skills: int = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()

func _build() -> void:
	var vig := TextureRect.new()
	vig.texture = load("res://assets/vignette.png")
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.position = Vector2.ZERO
	vig.size = Vector2(1280, 720)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)
	hurt_overlay = ColorRect.new()
	hurt_overlay.color = Color(0.8, 0.1, 0.15, 0.0)
	hurt_overlay.position = Vector2.ZERO
	hurt_overlay.size = Vector2(1280, 720)
	hurt_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hurt_overlay)

	var cluster_bg := ColorRect.new()
	cluster_bg.color = Color(0.05, 0.04, 0.09, 0.72)
	cluster_bg.position = Vector2(10, 10)
	cluster_bg.size = Vector2(350, 178)
	cluster_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cluster_bg)
	var heart := TextureRect.new()
	heart.texture = load("res://assets/icon_heart.png")
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart.position = Vector2(18, 16)
	heart.size = Vector2(22, 22)
	heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(heart)
	health_label = Label.new()
	health_label.position = Vector2(46, 16)
	health_label.size = Vector2(140, 22)
	health_label.add_theme_font_size_override("font_size", 16)
	health_label.add_theme_color_override("font_color", Color(0.95, 0.9, 1.0))
	add_child(health_label)
	souls_label = Label.new()
	souls_label.position = Vector2(190, 16)
	souls_label.size = Vector2(160, 22)
	souls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	souls_label.add_theme_font_size_override("font_size", 16)
	souls_label.add_theme_color_override("font_color", Color(0.7, 0.92, 1.0))
	add_child(souls_label)
	health_bg = ColorRect.new()
	health_bg.color = Color(0.14, 0.08, 0.12, 0.95)
	health_bg.position = Vector2(20, 44)
	health_bg.size = Vector2(320, 12)
	health_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(health_bg)
	health_fill = ColorRect.new()
	health_fill.color = Color(0.78, 0.22, 0.34, 1.0)
	health_fill.position = Vector2(22, 46)
	health_fill.size = Vector2(316, 8)
	health_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(health_fill)
	floor_label = Label.new()
	floor_label.position = Vector2(20, 62)
	floor_label.size = Vector2(330, 22)
	floor_label.add_theme_font_size_override("font_size", 13)
	floor_label.add_theme_color_override("font_color", Color(0.78, 0.74, 0.95))
	add_child(floor_label)
	ring_label = Label.new()
	ring_label.position = Vector2(20, 84)
	ring_label.size = Vector2(330, 20)
	ring_label.add_theme_font_size_override("font_size", 13)
	ring_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.55))
	add_child(ring_label)
	ring_bg = ColorRect.new()
	ring_bg.color = Color(0.12, 0.1, 0.08, 0.95)
	ring_bg.position = Vector2(20, 106)
	ring_bg.size = Vector2(320, 8)
	ring_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ring_bg)
	ring_fill = ColorRect.new()
	ring_fill.color = Color(0.85, 0.65, 0.3, 1.0)
	ring_fill.position = Vector2(22, 107)
	ring_fill.size = Vector2(316, 6)
	ring_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ring_fill)
	boons_label = Label.new()
	boons_label.position = Vector2(20, 118)
	boons_label.size = Vector2(330, 20)
	boons_label.add_theme_font_size_override("font_size", 12)
	boons_label.add_theme_color_override("font_color", Color(0.88, 0.82, 0.62))
	add_child(boons_label)
	items_label = Label.new()
	items_label.position = Vector2(20, 138)
	items_label.size = Vector2(336, 32)
	items_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	items_label.add_theme_font_size_override("font_size", 11)
	items_label.add_theme_color_override("font_color", Color(0.62, 0.9, 1.0))
	add_child(items_label)

	# ability slots (bottom-left): up to six skills plus blink; only born slots are shown
	for i in range(7):
		var row: Array = []
		var pos := Vector2(22.0 + float(i) * 54.0, 642.0)
		var slot_bg := ColorRect.new()
		slot_bg.color = Color(0.07, 0.05, 0.12, 0.85)
		slot_bg.position = pos
		slot_bg.size = Vector2(46.0, 46.0)
		slot_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(slot_bg)
		row.append(slot_bg)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = pos + Vector2(3, 3)
		icon.size = Vector2(40, 40)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(icon)
		row.append(icon)
		ability_icons.append(icon)
		var overlay := ColorRect.new()
		overlay.color = Color(0, 0, 0, 0)
		overlay.position = pos
		overlay.size = Vector2(46, 46)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(overlay)
		row.append(overlay)
		ability_overlays.append(overlay)
		var key_label := Label.new()
		key_label.text = ability_keys[i]
		key_label.position = pos + Vector2(0, 46)
		key_label.size = Vector2(46, 16)
		key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key_label.add_theme_font_size_override("font_size", 11)
		key_label.add_theme_color_override("font_color", Color(0.75, 0.72, 0.9))
		add_child(key_label)
		row.append(key_label)
		var cd_label := Label.new()
		cd_label.text = ""
		cd_label.position = pos + Vector2(0, 24)
		cd_label.size = Vector2(46, 20)
		cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_label.add_theme_font_size_override("font_size", 12)
		cd_label.add_theme_color_override("font_color", Color(1, 1, 1))
		add_child(cd_label)
		row.append(cd_label)
		ability_labels.append(cd_label)
		if i < 6:
			var lv_label := Label.new()
			lv_label.text = ""
			lv_label.position = pos + Vector2(0, -15)
			lv_label.size = Vector2(46, 14)
			lv_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lv_label.add_theme_font_size_override("font_size", 10)
			lv_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.5))
			add_child(lv_label)
			row.append(lv_label)
			ability_level_labels.append(lv_label)
		ability_rows.append(row)

	# boss bar
	boss_bg = ColorRect.new()
	boss_bg.color = Color(0.08, 0.05, 0.1, 0.85)
	boss_bg.position = Vector2(380, 44)
	boss_bg.size = Vector2(520, 16)
	boss_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(boss_bg)
	boss_fill = ColorRect.new()
	boss_fill.color = Color(0.72, 0.3, 0.95, 1.0)
	boss_fill.position = Vector2(382, 46)
	boss_fill.size = Vector2(516, 12)
	boss_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(boss_fill)
	boss_name_label = Label.new()
	boss_name_label.position = Vector2(380, 16)
	boss_name_label.size = Vector2(520, 26)
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.add_theme_font_size_override("font_size", 20)
	boss_name_label.add_theme_color_override("font_color", Color(0.95, 0.82, 1.0))
	boss_name_label.add_theme_color_override("font_shadow_color", Color(0.1, 0.04, 0.2, 1.0))
	boss_name_label.add_theme_constant_override("shadow_offset_x", 2)
	boss_name_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(boss_name_label)

	# minimap backing
	minimap_bg = ColorRect.new()
	minimap_bg.color = Color(0.05, 0.04, 0.09, 0.75)
	minimap_bg.position = Vector2(1134, 10)
	minimap_bg.size = Vector2(130, 110)
	minimap_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap_bg)
	minimap = load("res://scripts/Minimap.gd").new()
	minimap.position = Vector2(1150, 20)
	minimap.size = Vector2(100, 80)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap)
	pause_button = Button.new()
	pause_button.text = "II"
	pause_button.position = Vector2(1226, 128)
	pause_button.size = Vector2(38, 32)
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.tooltip_text = "Pause (Esc / Start)"
	pause_button.add_theme_font_size_override("font_size", 14)
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.12, 0.08, 0.22, 0.92)
	psb.border_color = Color(0.5, 0.36, 0.82, 1.0)
	psb.set_border_width_all(2)
	psb.set_corner_radius_all(5)
	pause_button.add_theme_stylebox_override("normal", psb)
	var psbh := psb.duplicate()
	psbh.bg_color = Color(0.22, 0.15, 0.36, 0.98)
	pause_button.add_theme_stylebox_override("hover", psbh)
	pause_button.add_theme_stylebox_override("pressed", psbh)
	pause_button.add_theme_stylebox_override("focus", psbh)
	pause_button.pressed.connect(_on_pause_pressed)
	add_child(pause_button)

	flash_label = Label.new()
	flash_label.position = Vector2(100, 296)
	flash_label.size = Vector2(1080, 52)
	flash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flash_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	flash_label.add_theme_font_size_override("font_size", 21)
	flash_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.9))
	flash_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	flash_label.add_theme_constant_override("outline_size", 5)
	flash_label.modulate.a = 0.0
	add_child(flash_label)

	var hint := Label.new()
	hint.position = Vector2(250, 700)
	hint.size = Vector2(1010, 18)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.text = "WASD/Stick move  ·  J/A attack  ·  Skills: only your born buttons (Q E R T C V)  ·  SPACE/B blink  ·  F/LB sacrifice  ·  G/R3 item  ·  ESC/Start pause"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.62, 0.58, 0.8, 0.9))
	add_child(hint)
	refresh_skills()

func _on_pause_pressed() -> void:
	Sfx.play("ui", 1.0, -4.0)
	pause_pressed.emit()

func show_flash(text: String) -> void:
	flash_label.text = text
	flash_timer = 1.6
	flash_label.modulate.a = 1.0

func show_floor_banner(floor_number: int, act_text: String = "") -> void:
	var omen_txt: String = RunState.omen_name()
	var prefix: String = "Floor %d/%d" % [floor_number, RoomGenerator.FLOOR_COUNT]
	if act_text != "":
		prefix += " — " + act_text
	if RunState.omen != "none":
		show_flash("%s  ·  %s: %s" % [prefix, omen_txt, RunState.omen_desc()])
	else:
		show_flash("%s  ·  %s" % [prefix, omen_txt])

func refresh_skills() -> void:
	var slot_total: int = clampi(RunState.skill_slot_count(), 1, 6)
	for i in range(ability_rows.size()):
		var is_blink_row: bool = i == 6
		var show_row: bool = is_blink_row or i < slot_total
		for node in ability_rows[i]:
			node.visible = show_row
	if blink_slot_pos != slot_total and ability_rows.size() > 6:
		var dx: float = float(slot_total - blink_slot_pos) * 54.0
		for node in ability_rows[6]:
			node.position.x += dx
		blink_slot_pos = slot_total
	var icons: Array[String] = []
	for id in RunState.skills:
		icons.append(RunState.skill_icon(str(id)))
	icons.append("res://assets/icon_dash.png")
	shown_skills = RunState.skills.size()
	for i in range(ability_icons.size()):
		var icon: TextureRect = ability_icons[i]
		var blink_index: int = ability_icons.size() - 1
		var available: bool = i < RunState.skills.size() or i == blink_index
		if available and i < icons.size() and ResourceLoader.exists(icons[i]):
			icon.texture = load(icons[i])
			icon.modulate = Color(1, 1, 1, 1)
		else:
			icon.texture = null
			icon.modulate = Color(0.4, 0.4, 0.5, 0.5)
		if i < ability_level_labels.size():
			var lv_label: Label = ability_level_labels[i]
			if i < RunState.skills.size():
				var lv: int = RunState.skill_level(str(RunState.skills[i]))
				lv_label.text = ("Lv%d" % lv) if lv > 1 else ""
			else:
				lv_label.text = ""

func update_minimap(data: Dictionary, visited_map: Dictionary, current: int) -> void:
	if minimap == null:
		return
	var w: int = int(data.get("width", 4))
	var h: int = int(data.get("height", 3))
	var mm_w: float = float(w) * 20.0 - 4.0
	var mm_h: float = float(h) * 20.0 - 4.0
	var pos := Vector2(1280.0 - mm_w - 18.0, 18.0)
	minimap.position = pos
	minimap.size = Vector2(mm_w, mm_h)
	minimap.update_data(data, visited_map, current)
	minimap_bg.position = pos - Vector2(9.0, 9.0)
	minimap_bg.size = Vector2(mm_w + 18.0, mm_h + 18.0)
	if pause_button:
		pause_button.position = Vector2(1280.0 - 54.0, pos.y + mm_h + 14.0)

func _set_cd_display(slot: int, remaining: float, base: float) -> void:
	if slot < 0 or slot >= ability_overlays.size():
		return
	var ratio: float = 0.0
	if base > 0.0:
		ratio = clampf(remaining / base, 0.0, 1.0)
	var overlay: ColorRect = ability_overlays[slot]
	overlay.color = Color(0.0, 0.0, 0.0, 0.6 * ratio)
	var label: Label = ability_labels[slot]
	if remaining > 0.05:
		label.text = "%.1f" % remaining
	else:
		label.text = ""

func _process(delta: float) -> void:
	var hp_ratio: float = 0.0
	if UIManager.max_health > 0.0:
		hp_ratio = clampf(UIManager.health / UIManager.max_health, 0.0, 1.0)
	health_fill.size.x = 316.0 * hp_ratio
	health_label.text = "HP %d/%d" % [int(ceil(UIManager.health)), int(UIManager.max_health)]
	souls_label.text = "Souls: %d" % UIManager.souls
	var ftxt: String = "Floor %d/%d  ·  Act %d  ·  Rooms %d/%d" % [UIManager.floor_index, RoomGenerator.FLOOR_COUNT, RoomGenerator.floor_act(UIManager.floor_index), UIManager.room_index, UIManager.room_total]
	if RunState.omen != "none":
		ftxt += "  ·  " + RunState.omen_name()
	if SaveManager.cycle > 1:
		ftxt += "  ·  Cycle %d" % SaveManager.cycle
	floor_label.text = ftxt
	if RunState.ring_level >= RunState.RING_MAX_LEVEL:
		ring_label.text = "Ring Lv %d (max)  ·  %s" % [RunState.ring_level, RunState.form_name()]
	else:
		ring_label.text = "Ring Lv %d  ·  %d/%d XP  ·  %s" % [RunState.ring_level, RunState.ring_xp, RunState.ring_xp_needed(), RunState.form_name()]
	ring_fill.size.x = 316.0 * RunState.ring_progress()
	boons_label.text = "Boons %d  ·  %s  ·  %s  ·  Buttons %d/%d" % [RunState.boons.size(), RunState.bearer_name(), RunState.school_name(), RunState.skills.size(), RunState.skill_slot_count()]
	if items_label:
		var names: Array[String] = []
		for it in RunState.items:
			names.append(RunState.item_name(str(it)))
		var item_txt: String = "none" if names.is_empty() else ", ".join(names)
		items_label.text = "Relics %d  ·  Items [G]: %s" % [RunState.relics.size(), item_txt]
	if shown_skills != RunState.skills.size():
		refresh_skills()
	hurt_overlay.color = Color(0.8, 0.1, 0.15, 0.16 * hp_ratio if hp_ratio < 0.35 else 0.0)
	var players = get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		var player = players[0]
		for i in range(6):
			if i < RunState.skills.size():
				var t: float = float(player.spell_timers[i])
				var base: float = maxf(0.1, RunState.skill_cd_now(str(RunState.skills[i])) * RunState.spell_cd_mult * RunState.omen_cd_mult())
				_set_cd_display(i, t, base)
			else:
				_set_cd_display(i, 0.0, 1.0)
		_set_cd_display(6, float(player.dash_cooldown_timer), maxf(0.1, float(player.dash_cd) * RunState.dash_cd_mult))
	if UIManager.boss_max > 0.0 and UIManager.boss_name != "":
		var r: float = clampf(UIManager.boss_health / UIManager.boss_max, 0.0, 1.0)
		boss_bg.visible = true
		boss_fill.visible = true
		boss_name_label.visible = true
		boss_name_label.text = UIManager.boss_name
		boss_fill.size.x = 516.0 * r
	else:
		boss_bg.visible = false
		boss_fill.visible = false
		boss_name_label.visible = false
	if flash_timer > 0.0:
		flash_timer -= delta
		flash_label.modulate.a = clampf(flash_timer / 1.6, 0.0, 1.0)
	else:
		flash_label.modulate.a = 0.0
