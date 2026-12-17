extends Node

# Registers controller + keyboard bindings at runtime so gamepad play works
# even though project.godot only lists keyboard keys.

func _ready() -> void:
	for action in ["pause", "move_left", "move_right", "move_up", "move_down", "attack", "dash", "spell_a", "spell_b", "spell_c", "spell_d", "spell_e", "spell_f", "sacrifice", "use_item"]:
		_ensure(action)
	_add_key_event("pause", KEY_ESCAPE)
	_add_key_event("move_left", KEY_A)
	_add_key_event("move_right", KEY_D)
	_add_key_event("move_up", KEY_W)
	_add_key_event("move_down", KEY_S)
	_add_key_event("attack", KEY_J)
	_add_key_event("dash", KEY_SPACE)
	_add_key_event("spell_a", KEY_Q)
	_add_key_event("spell_b", KEY_E)
	_add_key_event("spell_c", KEY_R)
	_add_key_event("spell_d", KEY_T)
	_add_key_event("spell_e", KEY_C)
	_add_key_event("spell_f", KEY_V)
	_add_key_event("sacrifice", KEY_F)
	_add_key_event("use_item", KEY_G)

	_add_joy_button("attack", JOY_BUTTON_A)
	_add_joy_button("dash", JOY_BUTTON_B)
	_add_joy_button("spell_a", JOY_BUTTON_X)
	_add_joy_button("spell_b", JOY_BUTTON_Y)
	_add_joy_button("spell_c", JOY_BUTTON_RIGHT_SHOULDER)
	_add_joy_button("spell_d", JOY_BUTTON_BACK)
	_add_joy_axis("spell_e", JOY_AXIS_TRIGGER_LEFT, 1.0)
	_add_joy_axis("spell_f", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_add_joy_button("sacrifice", JOY_BUTTON_LEFT_SHOULDER)
	_add_joy_button("pause", JOY_BUTTON_START)
	_add_joy_button("use_item", JOY_BUTTON_RIGHT_STICK)

	_add_joy_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_button("move_left", JOY_BUTTON_DPAD_LEFT)
	_add_joy_button("move_right", JOY_BUTTON_DPAD_RIGHT)
	_add_joy_button("move_up", JOY_BUTTON_DPAD_UP)
	_add_joy_button("move_down", JOY_BUTTON_DPAD_DOWN)

	# Make sure menus navigate with a controller too.
	for ui_action in ["ui_left", "ui_right", "ui_up", "ui_down", "ui_accept", "ui_cancel"]:
		_ensure(ui_action)
	_add_joy_axis("ui_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis("ui_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis("ui_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis("ui_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_button("ui_left", JOY_BUTTON_DPAD_LEFT)
	_add_joy_button("ui_right", JOY_BUTTON_DPAD_RIGHT)
	_add_joy_button("ui_up", JOY_BUTTON_DPAD_UP)
	_add_joy_button("ui_down", JOY_BUTTON_DPAD_DOWN)
	_add_joy_button("ui_accept", JOY_BUTTON_A)
	_add_joy_button("ui_cancel", JOY_BUTTON_B)

func _ensure(action: String) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.35)

func _has_event(action: String, ev: InputEvent) -> bool:
	for existing in InputMap.action_get_events(action):
		if ev is InputEventKey and existing is InputEventKey:
			if existing.physical_keycode == ev.physical_keycode and existing.keycode == ev.keycode:
				return true
		elif ev is InputEventJoypadButton and existing is InputEventJoypadButton:
			if existing.button_index == ev.button_index:
				return true
		elif ev is InputEventJoypadMotion and existing is InputEventJoypadMotion:
			if existing.axis == ev.axis and signf(existing.axis_value) == signf(ev.axis_value):
				return true
	return false

func _add_joy_button(action: String, button: int) -> void:
	_ensure(action)
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = true
	if _has_event(action, ev):
		return
	InputMap.action_add_event(action, ev)

func _add_joy_axis(action: String, axis: int, value: float) -> void:
	_ensure(action)
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	if _has_event(action, ev):
		return
	InputMap.action_add_event(action, ev)

func _add_key_event(action: String, keycode: int) -> void:
	_ensure(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	if _has_event(action, ev):
		return
	InputMap.action_add_event(action, ev)
