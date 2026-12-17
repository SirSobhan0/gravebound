extends Node2D

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()

	for action in ["attack", "dash", "spell_a", "spell_b", "spell_c", "spell_d", "sacrifice", "use_item", "pause", "move_left", "move_right", "move_up", "move_down"]:
		var has_joy := false
		for e in InputMap.action_get_events(action):
			if e is InputEventJoypadButton or e is InputEventJoypadMotion:
				has_joy = true
		if not has_joy:
			failures.append("no gamepad binding for " + action)
	for ui_action in ["ui_accept", "ui_cancel", "ui_left", "ui_right", "ui_up", "ui_down"]:
		var has_joy2 := false
		for e2 in InputMap.action_get_events(ui_action):
			if e2 is InputEventJoypadButton or e2 is InputEventJoypadMotion:
				has_joy2 = true
		if not has_joy2:
			failures.append("no gamepad binding for " + ui_action)
	if not InputMap.has_action("pause"):
		failures.append("pause action missing")
	else:
		var has_key := false
		for e3 in InputMap.action_get_events("pause"):
			if e3 is InputEventKey and (e3.physical_keycode == KEY_ESCAPE or e3.keycode == KEY_ESCAPE):
				has_key = true
		if not has_key:
			failures.append("ESC not bound to pause")

	RunState.reset()
	RoomGenerator.next_floor_index = 1
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(1, 321)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.process_frame
	var pm = floor_node.pause_menu
	if pm == null:
		failures.append("pause menu missing from floor")
	else:
		if floor_node.hud == null or not floor_node.hud.pause_pressed.is_connected(floor_node._on_pause_pressed):
			failures.append("hud pause button not connected")
		floor_node.hud.pause_pressed.emit()
		await tree.process_frame
		if not get_tree().paused:
			failures.append("hud pause button did not pause the tree")
		if not pm.visible:
			failures.append("pause menu not visible after pause")
		var player = floor_node.player
		var pos_before: Vector2 = player.position
		await tree.process_frame
		await tree.physics_frame
		if player.position != pos_before:
			failures.append("player moved while paused")
		pm.resume()
		await tree.process_frame
		if get_tree().paused:
			failures.append("resume did not unpause the tree")
		if pm.visible:
			failures.append("pause menu still visible after resume")
		# pause action via input event toggles too
		var ev := InputEventAction.new()
		ev.action = "pause"
		ev.pressed = true
		Input.parse_input_event(ev)
		await tree.process_frame
		await tree.process_frame
		if not get_tree().paused:
			failures.append("pause input action did not pause")
		pm.resume()
		await tree.process_frame
	floor_node.queue_free()
	await tree.process_frame
	if get_tree().paused:
		get_tree().paused = false

	if failures.is_empty():
		print("INPUT_TEST_PASS gamepad_bindings=ok pause_menu=ok")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("INPUT_TEST_FAIL")
		tree.quit(1)
