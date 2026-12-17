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
	_label(panel, "Move — WASD / Left stick\nMelee — J / A\nBlink teleport — Space / B\nSkill 1–6 — Q E R T C V / X Y RB Back LT RT\nSacrifice minion — F / LB\nUse item — G / R3\nPause — Esc / Start\nDraft a card — 1 2 3 / D-pad + A\nReroll draft — R  (15 souls)\nMute sound — M", Vector2(28, 86), Vector2(380, 250), 14)

	_section(panel, "BEARERS", Vector2(28, 350), Color(0.95, 0.82, 0.55))
	_label(panel, "The Ring picks at random from 12 mortals — lich, knight, pyromancer, rogue, ranger, cleric, barbarian, wretch, duelist, necromancer, sorcerer or berserker. Each starts with one skill and a party sized by depth (floor 1 is alone).\nBorn skill buttons are the only skill keys the mortal ever gets: a floor-scaled norm (1 to 6 by depth) plus class tendency (rogue/duelist/ranger/sorcerer/necromancer +1, berserker -1) and a 22% mutation (+1 button and +1 starting skill; 5% for +2). Starting skills are always from the bearer's own class school.", Vector2(28, 376), Vector2(380, 150), 11)

	_section(panel, "THE DUNGEON", Vector2(432, 60), Color(0.95, 0.82, 0.55))
	_label(panel, "• 100 floors in 5 acts. Seven boss styles cycle every 7 floors; each floor is a bigger maze.\n• Floors 2+: a random Omen twists the rules — Blood Moon, Iron Hide, Soul Tide, Silence, Frenzy or Grave Wind.\n• Shrine heals 35%. Chest: 40 souls, 10 HP, an item, sometimes a relic. Blood Altar: 18% max HP for a boon. Library: free skill (your Echo first). Cursed chest: ambush + item.\n• 15 enemies incl. Bombers, Acolytes, Splitters, Mirror Wraiths, Summoners, Juggernauts, Censer Wraiths (poison smoke), Bone Ballistas (telegraphed shots) and Cinder Thralls (fast packs). Bosses: Warden, Sovereign, Regent, Silent Choir, Devourer, Bone Tyrant, Ashen Widow — each drops a relic and item.", Vector2(432, 86), Vector2(398, 236), 11)

	_section(panel, "THE RING & BOONS", Vector2(432, 326), Color(0.95, 0.82, 0.55))
	_label(panel, "• Die and the Ring stays on that floor (1–100). The next run may begin there or from Floor 1.\n• Kills feed the Ring: levels give HP/attack/skill power, offer skill drafts at 2/4/6/8/10/12/14 only while born buttons are empty, draft boons at 3/5/8/12/16/20/24/28, and change form at 3/5/7 (mortal → lich). The Ring never adds a skill button.\n• Skill levels: drafting a skill you know refines it to Lv3 (+30% power, -8% cooldown, +1 projectile per level).\n• Ring spells (level 6+): Bind the Dead, Harvest Souls, Ring Pulse, Death Gate, Soul Chains.\n• Relics are unique artifacts; items (G / R3) are one-use. Party grows with depth; looks are picked from 36 portraits so no two members match.", Vector2(432, 352), Vector2(398, 262), 10)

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
