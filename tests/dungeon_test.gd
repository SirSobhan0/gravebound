extends Node2D

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	var expected_sizes := {1: 12, 2: 15, 3: 20, 4: 24, 5: 30}
	SaveManager.begin_test_save()

	for f in [1, 2, 3, 4, 5]:
		for seed_v in [12345, 777, 2026]:
			var data = RoomGenerator.generate_floor(f, seed_v)
			var rooms: Array = data.get("rooms", [])
			if not RoomGenerator.OMENS.has(str(data.get("omen", ""))):
				failures.append("floor %d has invalid omen: %s" % [f, str(data.get("omen", "<missing>"))])
			if rooms.size() != expected_sizes[f]:
				failures.append("floor %d room count %d != %d" % [f, rooms.size(), expected_sizes[f]])
			var w: int = int(data.get("width", 0))
			var h: int = int(data.get("height", 0))
			if w * h != rooms.size():
				failures.append("floor %d grid mismatch" % f)
			var boss_count := 0
			for r in rooms:
				if r.get("is_boss", false):
					boss_count += 1
				var nb: Dictionary = r.get("neighbors", {})
				for d in nb.keys():
					var nidx: int = int(nb[d])
					if nidx < 0:
						continue
					var other: Dictionary = rooms[nidx]
					var opp := "s"
					if d == "n":
						opp = "s"
					elif d == "s":
						opp = "n"
					elif d == "e":
						opp = "w"
					else:
						opp = "e"
					if int(other.get("neighbors", {}).get(opp, -1)) != int(r["index"]):
						failures.append("floor %d seed %d asymmetric link" % [f, seed_v])
						break
			if boss_count != 1:
				failures.append("floor %d boss count %d != 1" % [f, boss_count])
			var start: int = int(data.get("start", 0))
			var boss: int = int(data.get("boss", 0))
			if start == boss:
				failures.append("floor %d start == boss" % f)
			var seen := {start: true}
			var q: Array = [start]
			var head := 0
			while head < q.size():
				var cur: int = q[head]
				head += 1
				var nb2: Dictionary = rooms[cur].get("neighbors", {})
				for d2 in nb2.keys():
					var n: int = int(nb2[d2])
					if n >= 0 and not seen.has(n):
						seen[n] = true
						q.append(n)
			if seen.size() != rooms.size():
				failures.append("floor %d unreachable rooms %d/%d" % [f, seen.size(), rooms.size()])
			if int(rooms[boss].get("distance", 0)) < 2:
				failures.append("floor %d boss too close" % f)

	# Floor isolation: only the current room is instantiated; no boss before its room
	RunState.reset()
	RoomGenerator.next_floor_index = 1
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(1, 999)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.process_frame
	if floor_node.room_nodes.size() != 1:
		failures.append("floor built %d rooms eagerly" % floor_node.room_nodes.size())
	if floor_node.current_index != int(floor_node.floor_data.get("start", -1)):
		failures.append("floor did not start in start room")
	if not get_tree().get_nodes_in_group("enemy").is_empty():
		failures.append("enemies alive at start: %d" % get_tree().get_nodes_in_group("enemy").size())
	if get_tree().get_nodes_in_group("boss").size() != 0:
		failures.append("boss spawned before its room was entered")
	if get_tree().get_nodes_in_group("player").size() != 1:
		failures.append("player not spawned exactly once")
	var boss_idx: int = int(floor_node.floor_data.get("boss", -1))
	floor_node._enter_room(boss_idx, "e")
	await tree.process_frame
	if get_tree().get_nodes_in_group("boss").size() != 1:
		failures.append("boss missing in boss room")
	floor_node._enter_room(int(floor_node.floor_data.get("start", 0)), "w")
	await tree.process_frame
	var bosses = get_tree().get_nodes_in_group("boss")
	if not bosses.is_empty():
		var b0 = bosses[0]
		if b0.can_process():
			failures.append("boss still processing while inactive")
		if b0.is_visible_in_tree():
			failures.append("boss still visible while inactive")
	floor_node.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("DUNGEON_SMOKE_PASS floors=12/15/20/24/30 rooms, boss isolation ok")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("DUNGEON_SMOKE_FAIL")
		tree.quit(1)
