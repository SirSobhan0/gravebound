extends Node2D

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()

	var boss = load("res://scenes/Boss.tscn").instantiate()
	add_child(boss)
	boss.setup(100.0, 10.0, 50.0, "warden")
	var souls_before: int = Combat.run_souls
	boss.take_damage(150.0, "player")
	if Combat.run_souls < souls_before + 100:
		failures.append("boss kill did not award souls")
	if not boss.is_queued_for_deletion():
		failures.append("boss not freed after lethal damage")
	if UIManager.boss_max != 0.0:
		failures.append("boss bar not cleared on death")
	await tree.process_frame

	RunState.reset()
	RoomGenerator.next_floor_index = 3
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(3, 7)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.physics_frame
	var boss_idx: int = int(floor_node.floor_data.get("boss", -1))
	floor_node._enter_room(boss_idx, "e")
	await tree.process_frame
	var room = floor_node.room_nodes.get(boss_idx)
	if room == null:
		failures.append("boss room node missing")
	else:
		if not room.room_data.get("is_boss", false):
			failures.append("boss room not flagged")
		if room.door_open:
			failures.append("boss room door open while boss alive")
		var killed := 0
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.get_parent() == room:
				e.take_damage(999999.0, "player")
				killed += 1
		RunState.pending_skill_picks = 0
		RunState.pending_boon_picks = 0
		if killed < 1:
			failures.append("no boss enemy in boss room")
		await tree.process_frame
		await tree.process_frame
		if not room.is_cleared():
			failures.append("boss room not cleared after kills")
		if not room.door_open:
			failures.append("boss room door did not open after clear")
		room.exit_entered.emit("boss")
		if not floor_node.changing:
			failures.append("floor 3 did not advance toward the win screen")

	if failures.is_empty():
		print("RUN_SMOKE_PASS floors=3 bosses=3")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("RUN_SMOKE_FAIL")
		tree.quit(1)
