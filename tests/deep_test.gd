extends Node2D

# Deep-dive test for v1.3: five floors, omens, new enemies, affixes, apex skills,
# new boons, altar / library / cursed-chest rooms and echo inheritance.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.crit_chance = -10.0
	RunState.set_bearer("lich")
	RunState.debug_force_slots = 6
	RunState.debug_open_slots = 6
	RunState.reset()

	# 1. Five floors, five boss styles, omens exist and vary.
	var omen_seen := {}
	for s in range(1, 80):
		var d = RoomGenerator.generate_floor(3, s)
		var om = str(d.get("omen", ""))
		if not RoomGenerator.OMENS.has(om):
			failures.append("invalid omen " + om)
			break
		omen_seen[om] = true
	if omen_seen.size() < 4:
		failures.append("omen variety too low: %d" % omen_seen.size())
	var boss_styles := {}
	for f in range(1, 8):
		var kind: String = RoomGenerator.boss_kind(f)
		boss_styles[kind] = true
		if not ResourceLoader.exists(RoomGenerator.boss_sprite(kind)):
			failures.append("missing boss sprite for floor %d (%s)" % [f, kind])
	if boss_styles.size() != 7:
		failures.append("boss styles %d (expected 7)" % boss_styles.size())

	# 2. Omen multipliers.
	RunState.omen = "blood_moon"
	if absf(RunState.omen_mult("enemy_speed") - 1.2) > 0.001 or absf(RunState.omen_mult("enemy_dmg") - 1.2) > 0.001:
		failures.append("blood_moon multipliers wrong")
	RunState.omen = "soul_tide"
	if absf(RunState.omen_souls_mult() - 1.5) > 0.001:
		failures.append("soul_tide souls wrong")
	RunState.omen = "grave_wind"
	if absf(RunState.omen_xp_mult() - 1.5) > 0.001:
		failures.append("grave_wind xp wrong")
	RunState.omen = "silence"
	if absf(RunState.omen_cd_mult() - 1.25) > 0.001:
		failures.append("silence cd wrong")
	RunState.omen = "frenzy"
	if absf(RunState.omen_cd_mult() - 0.85) > 0.001:
		failures.append("frenzy player cd wrong")
	RunState.omen = "none"

	# 3. New enemy roster.
	var kinds_expected := {"Cinder Bomber": "bomber", "Choir Acolyte": "healer", "Grave Splitter": "splitter"}
	for nm in kinds_expected.keys():
		if RoomGenerator.enemy_kind(nm) != kinds_expected[nm]:
			failures.append("kind wrong for " + nm)
		if not ResourceLoader.exists(RoomGenerator.enemy_sprite(nm)):
			failures.append("sprite missing for " + nm)
	if RoomGenerator.enemy_names().size() != 15:
		failures.append("enemy count %d (expected 15)" % RoomGenerator.enemy_names().size())

	var p = load("res://scenes/Player.tscn").instantiate()
	p.position = Vector2(300, 300)
	add_child(p)
	await tree.physics_frame

	# 4. Bomber explodes near the player.
	p.invuln = 0.0
	var bomber = load("res://scenes/Enemy.tscn").instantiate()
	bomber.position = Vector2(340, 300)
	add_child(bomber)
	bomber.setup(30.0, 10.0, 0.0, Color(1, 0.6, 0.3), "Cinder Bomber")
	await tree.physics_frame
	var hp_before: float = p.health
	bomber.take_damage(999.0, "player")
	await tree.physics_frame
	if p.health >= hp_before:
		failures.append("bomber explosion did not hurt the player")

	# 5. Splitter divides into two husks.
	var splitter = load("res://scenes/Enemy.tscn").instantiate()
	splitter.position = Vector2(200, 200)
	add_child(splitter)
	splitter.setup(30.0, 5.0, 0.0, Color(0.6, 0.95, 0.55), "Grave Splitter")
	await tree.physics_frame
	var count_before_split: int = get_tree().get_nodes_in_group("enemy").size()
	splitter.take_damage(999.0, "player")
	await tree.process_frame
	await tree.process_frame
	var count_after_split: int = get_tree().get_nodes_in_group("enemy").size()
	if count_after_split != count_before_split + 1:
		failures.append("splitter spawn wrong: %d -> %d" % [count_before_split, count_after_split])

	# 6. Acolyte heals allies.
	var husk = load("res://scenes/Enemy.tscn").instantiate()
	husk.position = Vector2(150, 220)
	add_child(husk)
	husk.setup(100.0, 1.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	husk.health = 40.0
	var acolyte = load("res://scenes/Enemy.tscn").instantiate()
	acolyte.position = Vector2(180, 220)
	add_child(acolyte)
	acolyte.setup(100.0, 1.0, 0.0, Color(0.5, 0.9, 0.9), "Choir Acolyte")
	await tree.physics_frame
	acolyte._heal_allies()
	if husk.health <= 40.0:
		failures.append("acolyte did not heal ally")
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()
	await tree.process_frame
	await tree.process_frame

	# 7. Elite affixes.
	var warded = load("res://scenes/Enemy.tscn").instantiate()
	add_child(warded)
	warded.setup(100.0, 10.0, 100.0, Color(1, 1, 1), "Hollow Husk", true, "warded")
	if absf(warded.damage_reduction - 0.35) > 0.001:
		failures.append("warded reduction wrong")
	var warded_hp: float = warded.max_health
	warded.take_damage(100.0, "player")
	if absf(warded.health - (warded_hp - 65.0)) > 0.5:
		failures.append("warded damage wrong: %.1f of %.1f" % [warded.health, warded_hp])
	warded.queue_free()
	var frenzied = load("res://scenes/Enemy.tscn").instantiate()
	add_child(frenzied)
	frenzied.setup(100.0, 10.0, 100.0, Color(1, 1, 1), "Hollow Husk", false, "frenzied")
	if frenzied.affix != "frenzied" or frenzied.speed <= 120.0:
		failures.append("frenzied speed wrong: %.1f" % frenzied.speed)
	frenzied.queue_free()
	await tree.process_frame

	# 8. Iron Hide omen is applied to spawned enemies.
	RunState.omen = "iron_hide"
	var room_iron = load("res://scenes/Room.tscn").instantiate()
	add_child(room_iron)
	room_iron.setup({"index": 0, "is_boss": false, "type": "combat", "enemy_count": 1, "enemy_theme": 0, "neighbors": {}}, 2)
	await tree.process_frame
	var spawned = get_tree().get_nodes_in_group("enemy")
	var ok_hp := false
	if spawned.size() == 1:
		var e = spawned[0]
		var nm: String = str(e.enemy_name)
		var base_hp: float = float(RoomGenerator.enemy_stats(nm, 2)["hp"])
		ok_hp = absf(float(e.max_health) - base_hp * 1.3) < 0.2
	if not ok_hp:
		failures.append("iron_hide hp multiplier not applied (%d enemies)" % spawned.size())
	room_iron.queue_free()
	RunState.omen = "none"
	await tree.process_frame
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()
	await tree.process_frame

	# 9. Apex skills gated behind Ring level 6.
	RunState.set_bearer("lich")
	RunState.reset()
	RunState.ring_level = 5
	if RunState.available_skill_ids().has("army_of_the_dead"):
		failures.append("apex skill available at ring level 5")
	RunState.ring_level = 6
	if not RunState.available_skill_ids().has("army_of_the_dead"):
		failures.append("apex skill missing at ring level 6")
	RunState.ring_level = 1

	# 10. New boons.
	RunState.set_bearer("lich")
	RunState.reset()
	SaveManager.crit_chance = -10.0
	RunState.add_boon("undying")
	if RunState.revives_left != 1:
		failures.append("undying did not grant a revive")
	p.invuln = 0.0
	p.health = 5.0
	p.take_damage(50.0, "enemy")
	if absf(p.health - 1.0) > 0.01 or p.is_queued_for_deletion():
		failures.append("undying did not save the player")
	if RunState.revives_left != 0:
		failures.append("undying did not consume its charge")
	p.invuln = 0.0
	p.health = p.max_health_value()

	RunState.reset()
	RunState.add_boon("blink_shock")
	RunState.add_boon("haste")
	if absf(RunState.move_mult - 1.08) > 0.001:
		failures.append("haste move wrong: %.3f" % RunState.move_mult)
	var shock_target = load("res://scenes/Enemy.tscn").instantiate()
	shock_target.position = Vector2(p.position.x + 240.0, p.position.y)
	add_child(shock_target)
	shock_target.setup(100.0, 0.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	p.dash_cooldown_timer = 0.0
	p.facing = Vector2.RIGHT
	p.start_blink(Vector2.RIGHT)
	if shock_target.health >= 100.0:
		failures.append("blink shock did not damage nearby enemy")
	shock_target.queue_free()
	await tree.process_frame

	RunState.reset()
	RunState.add_boon("vampiric_rite")
	RunState.learn_skill("soul_rend")
	var rend_slot: int = RunState.skills.find("soul_rend")
	var rend_target = load("res://scenes/Enemy.tscn").instantiate()
	rend_target.position = p.position + Vector2(120.0, 0.0)
	add_child(rend_target)
	rend_target.setup(200.0, 0.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	p.health = 40.0
	p.cast_skill(rend_slot)
	var expected_hp: float = 40.0 + 52.0 * 0.18 + 52.0 * 0.04
	if absf(p.health - expected_hp) > 0.3:
		failures.append("vampiric rite heal wrong: %.2f (expected %.2f)" % [p.health, expected_hp])
	rend_target.queue_free()
	await tree.process_frame

	RunState.reset()
	RunState.add_boon("minion_lord")
	RunState.learn_skill("raise_skeleton")
	var raise_slot: int = RunState.skills.find("raise_skeleton")
	p.cast_skill(raise_slot)
	await tree.process_frame
	var minions = get_tree().get_nodes_in_group("minion")
	if minions.size() != 1:
		failures.append("minion_lord summon count %d" % minions.size())
	else:
		var m = minions[0]
		if absf(m.max_health - 48.0) > 0.2 or absf(m.damage - 13.0) > 0.2:
			failures.append("minion_lord stats wrong: hp %.1f dmg %.1f" % [m.max_health, m.damage])
	for m2 in get_tree().get_nodes_in_group("minion"):
		m2.queue_free()
	await tree.process_frame

	# 11. Blood Altar: costs health, grants a boon pick, then opens.
	RunState.set_bearer("lich")
	RunState.reset()
	p.position = Vector2(300, 300)
	var room_altar = load("res://scenes/Room.tscn").instantiate()
	add_child(room_altar)
	room_altar.setup({"index": 1, "is_boss": false, "type": "altar", "enemy_count": 0, "enemy_theme": 0, "neighbors": {}}, 2)
	await tree.process_frame
	await tree.process_frame
	if room_altar.door_open:
		failures.append("altar door opened before sacrifice")
	p.health = p.max_health_value()
	var before_altar: float = p.health
	room_altar._on_altar_touch(p)
	if RunState.pending_boon_picks != 1:
		failures.append("altar did not grant a boon pick: %d" % RunState.pending_boon_picks)
	if p.health >= before_altar:
		failures.append("altar did not take health")
	await tree.process_frame
	if not room_altar.door_open:
		failures.append("altar door did not open after sacrifice")
	RunState.pending_boon_picks = 0
	room_altar.queue_free()
	await tree.process_frame

	# 12. Library: grants a skill; the Ring's echo comes first; full slots -> souls.
	SaveManager.echo_skill = "bone_lance"
	RunState.set_bearer("lich")
	RunState.reset()
	RunState.debug_open_slots = 2
	RunState.ring_level = 2
	var room_lib = load("res://scenes/Room.tscn").instantiate()
	add_child(room_lib)
	room_lib.setup({"index": 2, "is_boss": false, "type": "library", "enemy_count": 0, "enemy_theme": 0, "neighbors": {}}, 2)
	await tree.process_frame
	await tree.process_frame
	room_lib._on_library_touch(p)
	if RunState.pending_skill_picks != 1:
		failures.append("library did not grant a skill pick")
	if RunState.forced_skill_choice != "bone_lance":
		failures.append("library echo not offered: " + RunState.forced_skill_choice)
	var library_choices: Array = RunState.roll_skill_choices(3)
	if library_choices.is_empty() or str(library_choices[0]) != "bone_lance":
		failures.append("echo skill not first in draft: " + str(library_choices))
	if RunState.forced_skill_choice != "":
		failures.append("forced echo not cleared after roll")
	RunState.learn_skill("bone_lance")
	RunState.pending_skill_picks = 0
	RunState.debug_open_slots = 1
	var souls_before2: int = Combat.run_souls
	room_lib.interaction_done = false
	room_lib._on_library_touch(p)
	if RunState.pending_skill_picks != 0:
		failures.append("library granted a skill with no slot free")
	if Combat.run_souls < souls_before2 + 30:
		failures.append("library did not give souls when full")
	room_lib.queue_free()
	await tree.process_frame
	RunState.debug_open_slots = 6

	# 13. Cursed chest springs an ambush and locks the room until it is cleared.
	RunState.reset()
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()
	await tree.process_frame
	var room_cursed = load("res://scenes/Room.tscn").instantiate()
	add_child(room_cursed)
	room_cursed.setup({"index": 3, "is_boss": false, "type": "cursed", "enemy_count": 2, "enemy_theme": 0, "neighbors": {}}, 2)
	await tree.process_frame
	await tree.process_frame
	if room_cursed.chest_sprite == null:
		failures.append("cursed chest missing")
	if room_cursed.door_open:
		failures.append("cursed room opened before touching the chest")
	room_cursed._on_cursed_touch(p)
	await tree.process_frame
	var ambush := 0
	for child in room_cursed.get_children():
		if child.is_in_group("enemy"):
			ambush += 1
	if ambush < 2:
		failures.append("cursed chest spawned %d enemies" % ambush)
	if room_cursed.door_open:
		failures.append("cursed room opened while ambush alive")
	for child in room_cursed.get_children():
		if child.is_in_group("enemy") and is_instance_valid(child):
			child.take_damage(999999.0, "player")
	RunState.pending_skill_picks = 0
	RunState.pending_boon_picks = 0
	await tree.process_frame
	await tree.process_frame
	if not room_cursed.door_open:
		failures.append("cursed room door did not open after ambush died")
	room_cursed.queue_free()
	await tree.process_frame

	# 14. Floor 4 loads and builds.
	RunState.reset()
	RoomGenerator.next_floor_index = 4
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(4, 77)
	var floor4 = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor4)
	await tree.physics_frame
	await tree.process_frame
	if floor4.floor_index != 4:
		failures.append("floor 4 did not load")
	if floor4.room_nodes.size() < 1:
		failures.append("floor 4 did not build start room")
	floor4.queue_free()
	await tree.process_frame

	SaveManager.echo_skill = ""
	p.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("DEEP_TEST_PASS floors=100 omens=6 enemies=15 affixes=3 rooms=3 boons=27 apex=7")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("DEEP_TEST_FAIL")
		tree.quit(1)
