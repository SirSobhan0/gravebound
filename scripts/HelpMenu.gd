extends Control

# In-hub help overlay: controls, dungeon rules, the Ring and boons.

signal closed

var close_btn: Button = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	if close_btn:
		close_btn.grab_focus.call_deferred()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.82)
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
	panel.position = Vector2(210, 28)
	panel.size = Vector2(860, 664)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	var title := Label.new()
	title.text = "HOW TO PLAY"
	title.position = Vector2(24, 12)
	title.size = Vector2(400, 40)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.88, 0.78, 1.0))
	panel.add_child(title)

	_section(panel, "CONTROLS", Vector2(28, 60), Color(0.95, 0.82, 0.55))
	_label(panel, "Move — WASD / Left stick\nMelee — J / A\nBlink teleport — Space / B\nSpell 1 (Bolt) — Q / X\nSpell 2 (Drain) — E / Y\nSpell 3 (Summon) — R / RB\nSacrifice minion — F / LB\nPause — Esc / Start\nDraft a card — 1 2 3 / D-pad + A\nReroll draft — R  (15 souls)\nMute sound — M", Vector2(28, 86), Vector2(380, 250), 15)

	_section(panel, "BEARERS", Vector2(28, 350), Color(0.95, 0.82, 0.55))
	_label(panel, "The Lich — balanced in all things.\nThe Knight — +30 HP, +4 attack, takes 15% less damage, slower.\nThe Pyromancer — +30% spell damage, -2 attack, frail.\nThe Rogue — fast, crits, stronger blink.", Vector2(28, 376), Vector2(380, 120), 14)

	_section(panel, "THE DUNGEON", Vector2(432, 60), Color(0.95, 0.82, 0.55))
	_label(panel, "• Clear every enemy to open a room's doors. Shrine and chest rooms need you to use them first.\n• Shrine heals 35%. Chest gives 40 souls and 10 HP. Spikes hurt.\n• The boss waits in the furthest room; its doors lock until it falls.\n• Elite rooms hold one gold, empowered enemy worth 40 souls.", Vector2(432, 86), Vector2(398, 190), 14)

	_section(panel, "THE RING & BOONS", Vector2(432, 290), Color(0.95, 0.82, 0.55))
	_label(panel, "• Die and the Ring stays on this floor. Your next run may begin there and drafts extra boons — or start from Floor 1 instead.\n• Beat the final boss: the Ring falls back to Floor 1 and the next cycle begins — enemies and bosses +25% stronger, essence +25% per cycle.\n• Boons are drafted between floors and stack to their limits: common 3, rare 2, epic 1.\n• Meta-upgrades: 8 tracks, 5 levels each, bought with banked essence at the Hub.", Vector2(432, 316), Vector2(398, 230), 14)

	close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.position = Vector2(640, 596)
	close_btn.size = Vector2(180, 46)
	close_btn.add_theme_font_size_override("font_size", 19)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.15, 0.1, 0.26, 0.98)
	bsb.border_color = Color(0.5, 0.36, 0.82, 1.0)
	bsb.set_border_width_all(2)
	bsb.set_corner_radius_all(6)
	close_btn.add_theme_stylebox_override("normal", bsb)
	var bsbh := bsb.duplicate()
	bsbh.bg_color = Color(0.26, 0.17, 0.42, 1.0)
	bsbh.border_color = Color(0.88, 0.68, 1.0, 1.0)
	close_btn.add_theme_stylebox_override("hover", bsbh)
	close_btn.add_theme_stylebox_override("focus", bsbh)
	close_btn.add_theme_stylebox_override("pressed", bsbh)
	close_btn.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))
	close_btn.pressed.connect(_close)
	panel.add_child(close_btn)
	var hint := Label.new()
	hint.text = "Esc / B to close"
	hint.position = Vector2(28, 612)
	hint.size = Vector2(300, 20)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.62, 0.58, 0.82))
	panel.add_child(hint)

func _section(panel: Panel, text: String, pos: Vector2, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(400, 22)
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", color)
	panel.add_child(l)

func _label(panel: Panel, text: String, pos: Vector2, size: Vector2, font_size: int) -> void:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.position = pos
	l.size = size
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color(0.82, 0.79, 0.95))
	panel.add_child(l)

func _close() -> void:
	Sfx.play("ui", 1.0, -4.0)
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
