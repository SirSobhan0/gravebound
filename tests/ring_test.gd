extends Node2D

# "The Ring Remembers": persistent floor progression, cycle (NG+) scaling,
# and starting deeper with extra boon picks.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	RunState.reset()

	# 1. The Ring only ever moves deeper on death and persists across reloads.
	SaveManager.remember_ring_floor(2)
	if SaveManager.ring_floor != 2:
		failures.append("ring did not move to floor 2")
	SaveManager.remember_ring_floor(1)
	if SaveManager.ring_floor != 2:
		failures.append("ring retreated to floor 1")
	SaveManager.ring_floor = 1
	SaveManager.changed = false
	SaveManager.load_game()
	if SaveManager.ring_floor != 2:
		failures.append("ring floor not persisted: %d" % SaveManager.ring_floor)
	SaveManager.remember_ring_floor(9)
	if SaveManager.ring_floor != SaveManager.RING_MAX_FLOOR:
		failures.append("ring floor not clamped: %d" % SaveManager.ring_floor)

	# 2. SpellSelect launches the run from the pending floor and queues the
	#    extra boon picks owed for skipped floors.
	RunState.reset()
	RunState.pending_start_floor = 3
	var spell_scene = load("res://scenes/SpellSelect.tscn").instantiate()
	add_child(spell_scene)
	await tree.process_frame
	var sf: int = spell_scene._start_floor()
	if sf != 3:
		failures.append("start floor wrong: %d" % sf)
	if RoomGenerator.next_floor_index != 3:
		failures.append("next floor index not set to 3: %d" % RoomGenerator.next_floor_index)
	if RunState.boons_to_pick != 2:
		failures.append("extra boon picks wrong: %d" % RunState.boons_to_pick)
	spell_scene.queue_free()
	await tree.process_frame
	RunState.pending_start_floor = 1
	RunState.boons_to_pick = 0

	# 3. Cycle scaling: enemies and bosses get tougher, essence scales up.
	SaveManager.reset_progress()
	SaveManager.save_game()
	var hp1: float = float(RoomGenerator.enemy_stats("Hollow Husk", 1)["hp"])
	var dmg1: float = float(RoomGenerator.enemy_stats("Hollow Husk", 1)["dmg"])
	if absf(hp1 - 24.0) > 0.01:
		failures.append("cycle 1 husk hp wrong: %.2f" % hp1)
	SaveManager.cycle = 2
	if absf(SaveManager.cycle_mult() - 1.25) > 0.001:
		failures.append("cycle_mult wrong: %.3f" % SaveManager.cycle_mult())
	if absf(SaveManager.cycle_essence_mult() - 1.25) > 0.001:
		failures.append("cycle_essence_mult wrong: %.3f" % SaveManager.cycle_essence_mult())
	var hp2: float = float(RoomGenerator.enemy_stats("Hollow Husk", 1)["hp"])
	var dmg2: float = float(RoomGenerator.enemy_stats("Hollow Husk", 1)["dmg"])
	if absf(hp2 - hp1 * 1.25) > 0.01:
		failures.append("cycle 2 husk hp not scaled: %.2f vs %.2f" % [hp2, hp1])
	if absf(dmg2 - dmg1 * 1.25) > 0.01:
		failures.append("cycle 2 husk dmg not scaled: %.2f vs %.2f" % [dmg2, dmg1])
	SaveManager.essence = 0
	SaveManager.add_essence(100)
	if SaveManager.essence != 125:
		failures.append("cycle essence bonus not applied: %d (expected 125)" % SaveManager.essence)
	SaveManager.cycle = 1

	# 4. Defeating the final boss: cycle increments and the Ring falls to floor 1.
	SaveManager.reset_progress()
	SaveManager.save_game()
	SaveManager.remember_ring_floor(3)
	SaveManager.complete_cycle()
	if SaveManager.cycle != 2:
		failures.append("cycle did not advance: %d" % SaveManager.cycle)
	if SaveManager.ring_floor != 1:
		failures.append("ring not reset to floor 1 after cycle: %d" % SaveManager.ring_floor)
	SaveManager.cycle = 1
	SaveManager.ring_floor = 3
	SaveManager.changed = false
	SaveManager.load_game()
	if SaveManager.cycle != 2 or SaveManager.ring_floor != 1:
		failures.append("cycle/ring reset not persisted: cycle=%d ring=%d" % [SaveManager.cycle, SaveManager.ring_floor])

	# 5. Banking souls at a floor's end respects the Grave Tithe essence bonus.
	RunState.reset()
	RunState.add_boon("grave_tithe")
	if absf(RunState.essence_mult - 1.2) > 0.001:
		failures.append("grave_tithe essence_mult wrong: %.2f" % RunState.essence_mult)
	SaveManager.reset_progress()
	SaveManager.save_game()
	Combat.run_souls = 100
	RoomGenerator.next_floor_index = 2
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(2, 909)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.physics_frame
	var essence_before: int = SaveManager.essence
	floor_node._bank_and_remember()
	var banked: int = SaveManager.essence - essence_before
	if banked != 120:
		failures.append("grave tithe banking wrong: %d (expected 120)" % banked)
	if SaveManager.ring_floor != 2:
		failures.append("banking did not remember ring floor 2: %d" % SaveManager.ring_floor)

	# 6. Death path (last: it switches scenes on the next frame).
	RunState.reset()
	SaveManager.reset_progress()
	SaveManager.save_game()
	Combat.run_souls = 55
	floor_node.changing = false
	floor_node._on_player_died()
	if SaveManager.run_deaths != 1:
		failures.append("death not recorded")
	if SaveManager.ring_floor != 2:
		failures.append("death did not keep ring on floor 2: %d" % SaveManager.ring_floor)
	if SaveManager.essence != 55:
		failures.append("souls not banked on death: %d" % SaveManager.essence)
	if not floor_node.changing:
		failures.append("floor did not lock on death")

	if failures.is_empty():
		print("RING_TEST_PASS ring_floor cycle=%d scaling=ok" % SaveManager.cycle)
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("RING_TEST_FAIL")
		tree.quit(1)
