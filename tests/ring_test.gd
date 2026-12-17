extends Node2D

# The Ring: persistent floor memory, cycle (NG+) scaling, live leveling that
# grants stats and skill slots, body transformation, boon drafts and banking.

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
	SaveManager.remember_ring_floor(SaveManager.RING_MAX_FLOOR + 1)
	if SaveManager.ring_floor != SaveManager.RING_MAX_FLOOR:
		failures.append("ring floor not clamped: %d" % SaveManager.ring_floor)

	# 2. Ring leveling: mortals start with one skill; born slots are the buttons from the start.
	RunState.set_bearer("lich")
	RunState.mutation_chance = 0.0
	RunState.heavy_mutation_chance = 0.0
	RunState.party_mutation_chance = 0.0
	RunState.debug_force_slots = 4
	RunState.debug_open_slots = -1
	RunState.reset()
	if RunState.ring_level != 1 or RunState.ring_xp != 0:
		failures.append("ring did not start at level 1")
	if RunState.skills.size() != 1:
		failures.append("mortal started with %d skills" % RunState.skills.size())
	if RunState.skill_slot_count() != 4:
		failures.append("born buttons not available at level 1: %d" % RunState.skill_slot_count())
	if RunState.form_name() != "Mortal":
		failures.append("level 1 form wrong: " + RunState.form_name())

	var hp_before: float = RunState.max_hp_bonus
	var atk_before: float = RunState.attack_flat
	RunState.add_ring_xp(RunState.ring_xp_needed())
	if RunState.ring_level != 2:
		failures.append("ring did not reach level 2: %d" % RunState.ring_level)
	if RunState.pending_skill_picks != 1:
		failures.append("level 2 did not grant a skill pick: %d" % RunState.pending_skill_picks)
	if RunState.skill_slot_count() != 4:
		failures.append("ring changed the born button count: %d" % RunState.skill_slot_count())
	if absf(RunState.max_hp_bonus - (hp_before + RunState.RING_HP_PER_LEVEL)) > 0.01:
		failures.append("level 2 did not grant HP")
	if absf(RunState.attack_flat - (atk_before + RunState.RING_ATTACK_PER_LEVEL)) > 0.01:
		failures.append("level 2 did not grant attack")

	var choices: Array = RunState.roll_skill_choices(3)
	if choices.size() != 3:
		failures.append("skill draft offered %d choices" % choices.size())
	for cid in choices:
		if RunState.skill_school(str(cid)) != RunState.bearer_school() and RunState.skill_school(str(cid)) != "ring":
			failures.append("draft offered a foreign school: " + str(cid))
	var new_pick: String = ""
	for cid in choices:
		if not RunState.knows_skill(str(cid)):
			new_pick = str(cid)
			break
	if new_pick == "":
		failures.append("draft offered no new skill to learn")
	if not RunState.learn_skill(new_pick):
		failures.append("could not learn drafted skill")
	if RunState.skills.size() != 2:
		failures.append("learning did not grow the loadout")

	# 3. Every further level stacks stats; forms change as the Ring is worn.
	while RunState.ring_level < 3:
		RunState.add_ring_xp(RunState.ring_xp_needed())
	if RunState.form_name() != "Marked":
		failures.append("level 3 form wrong: " + RunState.form_name())
	if RunState.pending_boon_picks < 1:
		failures.append("level 3 did not grant a boon draft")
	while RunState.ring_level < 5:
		RunState.add_ring_xp(RunState.ring_xp_needed())
	if RunState.form_name() != "Hollowed":
		failures.append("level 5 form wrong: " + RunState.form_name())
	if RunState.skill_slot_count() != 4:
		failures.append("level 5 slots wrong: %d" % RunState.skill_slot_count())
	while RunState.ring_level < 7:
		RunState.add_ring_xp(RunState.ring_xp_needed())
	if RunState.form_name() != "Lich":
		failures.append("level 7 form wrong: " + RunState.form_name())
	if RunState.skill_slot_count() != 4:
		failures.append("level 7 slots wrong: %d" % RunState.skill_slot_count())

	# 4. Skill draft overlay learns a skill and consumes the pending pick.
	RunState.pending_skill_picks = 1
	var before_skills: int = RunState.skills.size()
	var draft = load("res://scenes/SpellSelect.tscn").instantiate()
	draft.overlay_mode = false
	add_child(draft)
	await tree.process_frame
	if draft.cards.size() != 3:
		failures.append("draft overlay showed %d cards" % draft.cards.size())
	var learn_idx: int = -1
	for i in range(draft.choices.size()):
		if not RunState.knows_skill(str(draft.choices[i])):
			learn_idx = i
			break
	if learn_idx < 0:
		failures.append("draft overlay had no new skill")
	else:
		draft._pick(learn_idx)
		await tree.process_frame
	if RunState.skills.size() != before_skills + 1:
		failures.append("draft pick did not learn a skill")
	if RunState.pending_skill_picks != 0:
		failures.append("draft pick did not consume the pending pick")
	if is_instance_valid(draft):
		draft.queue_free()
	await tree.process_frame

	# 5. Starting deep is honoured and still begins with one skill.
	RunState.pending_start_floor = 3
	var bs = load("res://scenes/BearerSelect.tscn").instantiate()
	add_child(bs)
	await tree.process_frame
	if RunState.pending_start_floor != 3:
		failures.append("pending start floor lost")
	if RunState.skills.size() != 1:
		failures.append("deep start did not begin with one skill")
	bs.queue_free()
	await tree.process_frame
	RunState.pending_start_floor = 1
	RunState.boons_to_pick = 0

	# 6. Cycle scaling: enemies and bosses get tougher, essence scales up.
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

	# 7. Defeating the final boss: cycle increments and the Ring falls to floor 1.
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

	# 8. Banking souls at a floor's end respects the Grave Tithe essence bonus.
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

	# 9. Death path (last: it switches scenes on the next frame).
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
		print("RING_TEST_PASS ring_floor cycle=%d leveling=ok forms=ok" % SaveManager.cycle)
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("RING_TEST_FAIL")
		tree.quit(1)
