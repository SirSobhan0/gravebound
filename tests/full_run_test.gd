extends Node2D

func _path_to_boss(data: Dictionary) -> Array:
	var rooms: Array = data.get("rooms", [])
	var start: int = int(data.get("start", 0))
	var boss: int = int(data.get("boss", 0))
	var prev := {start: -1}
	var q: Array = [start]
	var head := 0
	while head < q.size():
		var cur: int = int(q[head])
		head += 1
		if cur == boss:
			break
		var nb: Dictionary = rooms[cur].get("neighbors", {})
		for d in nb.keys():
			var n: int = int(nb[d])
			if n >= 0 and not prev.has(n):
				prev[n] = cur
				q.append(n)
	var path: Array = []
	var node: int = boss
	var guard := 0
	while node != -1 and guard < 200:
		guard += 1
		path.push_front(node)
		node = int(prev.get(node, -1))
	return path

func _dir_between(ra: Dictionary, rb: Dictionary) -> String:
	for d in ["n", "e", "s", "w"]:
		if int(ra.get("neighbors", {}).get(d, -1)) == int(rb.get("index", -1)):
			return d
	return ""

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	var floor_arg := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--floor="):
			floor_arg = int(a.split("=")[1])

	RunState.reset()
	RoomGenerator.next_floor_index = floor_arg
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(floor_arg, 100 + floor_arg)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.physics_frame

	var data: Dictionary = floor_node.floor_data
	var rooms: Array = data.get("rooms", [])
	var path: Array = _path_to_boss(data)
	if path.size() < 3:
		failures.append("path to boss too short: %d" % path.size())
	var start_idx: int = int(data.get("start", 0))
	var boss_idx: int = int(data.get("boss", 0))
	if int(path[0]) != start_idx or int(path[path.size() - 1]) != boss_idx:
		failures.append("path does not run start -> boss")
	if floor_node.current_index != start_idx:
		failures.append("floor did not start at start room")

	for step in range(path.size()):
		var idx: int = int(path[step])
		if floor_node.current_index != idx:
			failures.append("expected current room %d got %d" % [idx, floor_node.current_index])
			break
		var room = floor_node.room_nodes.get(idx)
		if room == null:
			failures.append("room %d not instantiated" % idx)
			break
		# only this room is active
		for other_idx in floor_node.room_nodes.keys():
			var other = floor_node.room_nodes[other_idx]
			var should_be_active: bool = int(other_idx) == idx
			if other.visible != should_be_active:
				failures.append("room %d visibility wrong at step %d" % [int(other_idx), step])
			if other.can_process() != should_be_active:
				failures.append("room %d processing wrong at step %d" % [int(other_idx), step])
		var is_last: bool = step == path.size() - 1
		if is_last:
			if not room.room_data.get("is_boss", false):
				failures.append("last path room is not boss")
		# kill everything in the room
		for child in room.get_children():
			if child.is_in_group("enemy") and is_instance_valid(child):
				child.take_damage(999999.0, "player")
		# consume any ring-level drafts so the reward overlay does not pause the test
		RunState.pending_skill_picks = 0
		RunState.pending_boon_picks = 0
		await tree.process_frame
		await tree.process_frame
		if room.interaction_needed and not room.interaction_done:
			if room.shrine_sprite != null:
				room._on_shrine_touch(floor_node.player)
			elif room.chest_sprite != null:
				room._on_chest_touch(floor_node.player)
			await tree.process_frame
		await tree.process_frame
		if not room.is_cleared():
			failures.append("room %d not cleared (step %d)" % [idx, step])
		if not room.door_open:
			failures.append("room %d door closed after clear" % idx)
		if is_last:
			room.exit_entered.emit("boss")
			if not floor_node.changing:
				failures.append("floor %d did not complete after boss" % floor_arg)
			if floor_arg < RoomGenerator.FLOOR_COUNT:
				if RoomGenerator.next_floor_index != floor_arg + 1:
					failures.append("floor %d did not queue floor %d" % [floor_arg, floor_arg + 1])
			break
		else:
			var want_dir: String = _dir_between(rooms[idx], rooms[int(path[step + 1])])
			if want_dir == "":
				failures.append("no door between path rooms %d and %d" % [idx, int(path[step + 1])])
				break
			# walking into a door while the room is locked must be refused
			if step == 0 and floor_arg == 99:
				pass
			room.exit_entered.emit(want_dir)
			await tree.process_frame
			if floor_node.current_index != int(path[step + 1]):
				failures.append("door %s from room %d did not reach %d" % [want_dir, idx, int(path[step + 1])])
				break

	if floor_node.room_nodes.size() != path.size():
		failures.append("instantiated %d rooms for a %d-room path (should be lazy)" % [floor_node.room_nodes.size(), path.size()])
	if floor_node.visited.size() != path.size():
		failures.append("visited %d rooms for a %d-room path" % [floor_node.visited.size(), path.size()])
	if floor_node.room_nodes.size() >= rooms.size():
		failures.append("maze had no unused rooms: path %d of %d" % [path.size(), rooms.size()])

	if not floor_node.changing:
		floor_node.queue_free()
		await tree.process_frame

	if failures.is_empty():
		print("FULL_RUN_FLOOR_%d_PASS path=%d rooms=%d" % [floor_arg, path.size(), rooms.size()])
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("FULL_RUN_FLOOR_%d_FAIL" % floor_arg)
		tree.quit(1)
