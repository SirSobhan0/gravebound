extends Control

signal restart_requested
signal abandon_requested

var panel: Panel = null
var resume_btn: Button = null
var mute_btn: Button = null
var paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	visible = false

func _style_button(b: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.15, 0.1, 0.26, 0.98)
	sb.border_color = Color(0.5, 0.36, 0.82, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate()
	sbh.bg_color = Color(0.26, 0.17, 0.42, 1.0)
	sbh.border_color = Color(0.88, 0.68, 1.0, 1.0)
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("focus", sbh)
	b.add_theme_stylebox_override("pressed", sbh)
	b.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.05, 0.74)
	dim.position = Vector2(0, 0)
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	panel = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.06, 0.14, 1.0)
	sb.border_color = Color(0.52, 0.38, 0.86, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(420, 120)
	panel.size = Vector2(440, 480)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	var title := Label.new()
	title.text = "PAUSED"
	title.position = Vector2(0, 22)
	title.size = Vector2(440, 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.92, 0.82, 1.0))
	panel.add_child(title)
	var note := Label.new()
	note.text = "Esc / Start to resume"
	note.position = Vector2(0, 70)
	note.size = Vector2(440, 22)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.65, 0.62, 0.85))
	panel.add_child(note)
	resume_btn = Button.new()
	resume_btn.text = "Resume"
	resume_btn.position = Vector2(60, 118)
	resume_btn.size = Vector2(320, 54)
	resume_btn.add_theme_font_size_override("font_size", 22)
	_style_button(resume_btn)
	resume_btn.pressed.connect(_on_resume)
	panel.add_child(resume_btn)
	var restart_btn := Button.new()
	restart_btn.text = "Restart Floor"
	restart_btn.position = Vector2(60, 188)
	restart_btn.size = Vector2(320, 54)
	restart_btn.add_theme_font_size_override("font_size", 22)
	_style_button(restart_btn)
	restart_btn.pressed.connect(_on_restart)
	panel.add_child(restart_btn)
	var abandon_btn := Button.new()
	abandon_btn.text = "Abandon Run"
	abandon_btn.position = Vector2(60, 258)
	abandon_btn.size = Vector2(320, 54)
	abandon_btn.add_theme_font_size_override("font_size", 22)
	_style_button(abandon_btn)
	abandon_btn.pressed.connect(_on_abandon)
	panel.add_child(abandon_btn)
	mute_btn = Button.new()
	mute_btn.position = Vector2(60, 322)
	mute_btn.size = Vector2(320, 46)
	mute_btn.add_theme_font_size_override("font_size", 18)
	_style_button(mute_btn)
	mute_btn.pressed.connect(_on_mute)
	panel.add_child(mute_btn)
	_refresh_mute()
	var info := Label.new()
	info.text = "WASD/Stick move  ·  J/A attack  ·  Q E R T skills\nSPACE/B blink  ·  F/LB sacrifice minion  ·  M mute"
	info.position = Vector2(20, 390)
	info.size = Vector2(400, 50)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 13)
	info.add_theme_color_override("font_color", Color(0.62, 0.7, 0.88))
	panel.add_child(info)

func _refresh_mute() -> void:
	if mute_btn:
		mute_btn.text = "Sound: Off" if Sfx.muted else "Sound: On"

func _on_mute() -> void:
	Sfx.toggle_mute()
	_refresh_mute()
	Sfx.play("ui", 1.0, -4.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if paused:
			resume()
		else:
			open_menu()

func open_menu() -> void:
	if paused:
		return
	if not is_inside_tree():
		return
	paused = true
	visible = true
	get_tree().paused = true
	Sfx.play("ui", 1.0, -4.0)
	if resume_btn:
		resume_btn.grab_focus()

func resume() -> void:
	paused = false
	visible = false
	if is_inside_tree():
		get_tree().paused = false

func _on_resume() -> void:
	Sfx.play("ui", 1.0, -4.0)
	resume()

func _on_restart() -> void:
	paused = false
	visible = false
	if is_inside_tree():
		get_tree().paused = false
	restart_requested.emit()

func _on_abandon() -> void:
	paused = false
	visible = false
	if is_inside_tree():
		get_tree().paused = false
	abandon_requested.emit()
