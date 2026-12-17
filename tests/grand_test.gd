extends Node2D

# Grand test for the 100-floor scale-up: maze ladder, scaling, starting parties,
# relics, items, Ring spells (Bind the Dead), Grave Binding, new enemies and
# class sprites.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.crit_chance = -10.0
	RunState.mutation_chance = 0.0
	RunState.heavy_mutation_chance = 0.0
	RunState.party_mutation_chance = 0.0
	RunState.debug_force_slots = -1
	RunState.set_bearer("lich")
	RunState.reset()

	# 1. One hundred floors, all connected, all with valid omens and acts.
	var max_rooms := 0
	for f in range(1, 101):
		var data = RoomGenerator.generate_floor(f, f * 37 + 5)
		var rooms: Array = data.get("rooms", [])
		var grid: Vector2i = RoomGenerator.floor_grid(f)
		if rooms.size() != grid.x * grid.y:
			failures.append("floor %d grid mismatch" % f)
			break
		max_rooms = maxi(max_rooms, rooms.size())
		if not RoomGenerator.OMENS.has(str(data.get("omen", ""))):
			failures.append("floor %d bad omen" % f)
			break
		if int(data.get("act", 0)) < 1 or int(data.get("act", 0)) > 5:
			failures.append("floor %d act invalid" % f)
			break
		var boss_count := 0
		for r in rooms:
			if r.get("is_boss", false):
				boss_count += 1
		if boss_count != 1:
			failures.append("floor %d boss count %d" % [f, boss_count])
			break
		var start: int = int(data.get("start", 0))
		var seen := {start: true}
		var q: Array = [start]
		var head := 0
		while head < q.size():
			var cur: int = int(q[head])
			head += 1
			var nb: Dictionary = rooms[cur].get("neighbors", {})
			for d in nb.keys():
				var n: int = int(nb[d])
				if n >= 0 and not seen.has(n):
					seen[n] = true
					q.append(n)
		if seen.size() != rooms.size():
			failures.append("floor %d has unreachable rooms (%d/%d)" % [f, seen.size(), rooms.size()])
			break
	if RoomGenerator.FLOOR_COUNT != 100:
		failures.append("FLOOR_COUNT != 100")
	if max_rooms > 63 or max_rooms < 30:
		failures.append("room size range wrong: %d" % max_rooms)

	# 2. Bosses cycle across all five styles.
	var styles := {}
	for f in range(1, 101):
		styles[RoomGenerator.boss_kind(f)] = true
	if styles.size() != 7:
		failures.append("boss cycle styles %d (expected 7)" % styles.size())

	# 3. Enemy scaling: floor 1 baseline holds; floor 100 is far deadlier.
	var hp1: float = float(RoomGenerator.enemy_stats("Hollow Husk", 1)["hp"])
	var hp100: float = float(RoomGenerator.enemy_stats("Hollow Husk", 100)["hp"])
	if absf(hp1 - 24.0) > 0.01:
		failures.append("floor 1 husk hp changed: %.1f" % hp1)
	if hp100 <= hp1 * 5.0:
		failures.append("late-floor hp scaling too low: %.1f" % hp100)

	# 4. Starting parties scale with floor and class: floor 1 is a lone mortal.
	RunState.start_run("lich", 1)
	if RunState.alive_party().size() != 0:
		failures.append("floor 1 party %d (expected 0)" % RunState.alive_party().size())
	RunState.start_run("knight", 30)
	if RunState.alive_party().size() != 2:
		failures.append("floor 30 party %d (expected 2)" % RunState.alive_party().size())
	RunState.start_run("necromancer", 60)
	if RunState.alive_party().size() != 4:
		failures.append("necromancer party %d (expected 4)" % RunState.alive_party().size())
	RunState.start_run("lich", 80)
	if RunState.alive_party().size() != 4:
		failures.append("floor 80 party %d (expected 4)" % RunState.alive_party().size())

	# 5. Relics: 16 unique artifacts, effects applied, no duplicates.
	RunState.set_bearer("lich")
	RunState.reset()
	if RunState.RELICS.size() != 16:
		failures.append("relic count %d" % RunState.RELICS.size())
	for rid in RunState.RELIC_IDS:
		if not RunState.add_relic(str(rid)):
			failures.append("could not add relic " + str(rid))
	if RunState.relics.size() != 16:
		failures.append("relics not recorded")
	if RunState.add_relic("ashen_heart"):
		failures.append("relic duplicated")
	if RunState.roll_relic_choice() != "":
		failures.append("all relics owned but roll returned an id")
	if absf(RunState.spell_mult - 1.2) > 0.001:
		failures.append("grave_lens spell_mult wrong: %.2f" % RunState.spell_mult)
	if RunState.party_max != 6:
		failures.append("death_march party_max wrong: %d" % RunState.party_max)
	if absf(RunState.damage_dealt_mult - 1.25) > 0.001:
		failures.append("ring_of_ruin wrong")
	if absf(RunState.regen_per_sec - 0.01) > 0.0001:
		failures.append("soul_lantern wrong")

	# 6. Items: bag of three, one-use effects.
	RunState.reset()
	for i in range(3):
		if not RunState.add_item("health_flask"):
			failures.append("item add failed at %d" % i)
	if RunState.add_item("soul_bomb"):
		failures.append("item bag overflowed")
	var p = load("res://scenes/Player.tscn").instantiate()
	p.position = Vector2(300, 300)
	add_child(p)
	await tree.physics_frame
	p.health = 20.0
	p.use_first_item()
	if p.health <= 20.0:
		failures.append("health flask did not heal")
	if RunState.items.size() != 2:
		failures.append("item not consumed: %d left" % RunState.items.size())

	RunState.reset()
	RunState.add_item("soul_bomb")
	var bomb_target = load("res://scenes/Enemy.tscn").instantiate()
	bomb_target.position = Vector2(420, 300)
	add_child(bomb_target)
	bomb_target.setup(200.0, 0.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	p.use_first_item()
	if bomb_target.health >= 200.0:
		failures.append("soul bomb did not damage")
	bomb_target.queue_free()

	RunState.reset()
	RunState.add_item("grave_ward")
	p.use_first_item()
	if p.invuln < 2.0:
		failures.append("grave ward invuln wrong: %.1f" % p.invuln)

	RunState.reset()
	RunState.pending_skill_picks = 0
	RunState.pending_boon_picks = 0
	RunState.add_item("ring_shard")
	p.use_first_item()
	if RunState.ring_level < 2:
		failures.append("ring shard did not grant a Ring level")
	RunState.pending_skill_picks = 0
	RunState.pending_boon_picks = 0
	await tree.process_frame

	# 7. Ring spells: gated at Ring level 6; Bind the Dead moves a minion to the party.
	RunState.set_bearer("lich")
	RunState.reset()
	RunState.ring_level = 5
	for cid in RunState.available_skill_ids():
		if RunState.skill_school(str(cid)) == "ring":
			failures.append("ring spell offered before level 6")
	RunState.ring_level = 6
	var ring_avail := false
	for cid in RunState.available_skill_ids():
		if str(cid) == "bind_dead":
			ring_avail = true
	if not ring_avail:
		failures.append("bind_dead not offered at ring level 6")
	RunState.reset()
	RunState.ring_level = 6
	RunState.learn_skill("raise_skeleton")
	RunState.learn_skill("bind_dead")
	var raise_slot: int = RunState.skills.find("raise_skeleton")
	var bind_slot: int = RunState.skills.find("bind_dead")
	p.cast_skill(raise_slot)
	await tree.process_frame
	if get_tree().get_nodes_in_group("minion").size() != 1:
		failures.append("raise failed before bind")
	p.cast_skill(bind_slot)
	await tree.process_frame
	if get_tree().get_nodes_in_group("minion").size() != 0:
		failures.append("bound minion still counted as minion")
	if get_tree().get_nodes_in_group("party").size() != 1:
		failures.append("bound minion not in party: %d" % get_tree().get_nodes_in_group("party").size())
	if RunState.party.size() != 1 or str(RunState.party[0].get("source", "")) != "bound":
		failures.append("bound member not recorded")
	for g in get_tree().get_nodes_in_group("party"):
		g.queue_free()
	await tree.process_frame

	# 8. Grave Binding raises the slain into the party.
	RunState.set_bearer("lich")
	RunState.reset()
	RunState.add_boon("grave_binding")
	RunState.raise_chance = 1.0
	var victim = load("res://scenes/Enemy.tscn").instantiate()
	victim.position = Vector2(380, 300)
	add_child(victim)
	victim.setup(30.0, 5.0, 100.0, Color(1, 1, 1), "Crypt Reaver")
	await tree.physics_frame
	victim.take_damage(999.0, "player")
	await tree.process_frame
	if RunState.party.size() != 1:
		failures.append("grave binding did not raise a party member")
	elif str(RunState.party[0].get("klass", "")) != "Risen":
		failures.append("raised member klass wrong: " + str(RunState.party[0].get("klass", "")))
	RunState.pending_skill_picks = 0
	RunState.pending_boon_picks = 0

	# 9. New enemies: Mirror Wraith, Bone Summoner, Iron Juggernaut, Censer Wraith,
	#    Bone Ballista and Cinder Thrall.
	var new_names := ["Mirror Wraith", "Bone Summoner", "Iron Juggernaut", "Censer Wraith", "Bone Ballista", "Cinder Thrall"]
	for kind_name in new_names:
		var stats: Dictionary = RoomGenerator.enemy_stats(kind_name, 10)
		var e = load("res://scenes/Enemy.tscn").instantiate()
		e.position = Vector2(200, 300)
		add_child(e)
		e.setup(float(stats["hp"]), float(stats["dmg"]), float(stats["speed"]), stats["color"], kind_name)
		await tree.physics_frame
		if str(e.kind) != RoomGenerator.enemy_kind(kind_name):
			failures.append("new enemy kind wrong " + kind_name)
		if e.sprite == null or e.sprite.texture == null:
			failures.append("new enemy sprite missing " + kind_name)
		if kind_name == "Iron Juggernaut":
			p.invuln = 0.0
			p.health = p.max_health_value()
			var hp0: float = p.health
			e.global_position = p.global_position + Vector2(40.0, 0.0)
			e._ground_slam()
			if p.health >= hp0:
				failures.append("juggernaut slam did not damage")
		elif kind_name == "Bone Summoner":
			var before_sum: int = get_tree().get_nodes_in_group("enemy").size()
			e._summon_husk()
			if get_tree().get_nodes_in_group("enemy").size() <= before_sum:
				failures.append("summoner did not summon")
		elif kind_name == "Mirror Wraith":
			var before_pos: Vector2 = e.global_position
			e._teleport_near(p)
			if e.global_position.distance_to(before_pos) < 5.0:
				failures.append("mirror wraith did not teleport")
		e.queue_free()
		await tree.process_frame
		for extra in get_tree().get_nodes_in_group("enemy"):
			extra.queue_free()
		await tree.process_frame
	RunState.pending_skill_picks = 0
	RunState.pending_boon_picks = 0

	# 10. Class sprites exist for every bearer and the player uses them.
	for id in RunState.BEARER_ORDER:
		RunState.set_bearer(str(id))
		if not ResourceLoader.exists(RunState.bearer_sprite()):
			failures.append("missing class sprite for " + str(id))
	RunState.set_bearer("knight")
	RunState.reset()
	var knight = load("res://scenes/Player.tscn").instantiate()
	add_child(knight)
	await tree.process_frame
	if knight.sprite == null or knight.sprite.texture == null or not str(knight.sprite.texture.resource_path).contains("class_knight"):
		failures.append("player does not use the class sprite")
	knight.queue_free()
	await tree.process_frame

	# 11. Floor 100 instantiates and builds its start room.
	RunState.reset()
	RoomGenerator.next_floor_index = 100
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(100, 13)
	var floor100 = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor100)
	await tree.physics_frame
	await tree.process_frame
	if floor100.floor_index != 100:
		failures.append("floor 100 did not load: %d" % floor100.floor_index)
	if floor100.room_nodes.size() < 1:
		failures.append("floor 100 did not build its start room")
	floor100.queue_free()
	await tree.process_frame

	# 12. Skill levels: drafting a known skill refines it to level 3, never duplicates it.
	RunState.set_bearer("lich")
	RunState.reset()
	var lvl_id: String = str(RunState.skills[0])
	if RunState.skill_level(lvl_id) != 1:
		failures.append("fresh skill level wrong: %d" % RunState.skill_level(lvl_id))
	var drafted: Array = RunState.roll_skill_choices(3)
	if not drafted.has(lvl_id):
		failures.append("known skill refinement not offered in draft: " + str(drafted))
	if not RunState.learn_skill(lvl_id) or RunState.skill_level(lvl_id) != 2:
		failures.append("skill did not upgrade to level 2")
	if RunState.skills.size() != 1:
		failures.append("upgrading duplicated the skill slot")
	if not RunState.learn_skill(lvl_id) or RunState.skill_level(lvl_id) != 3:
		failures.append("skill did not upgrade to level 3")
	if RunState.learn_skill(lvl_id):
		failures.append("skill upgraded past level 3")
	if absf(RunState.skill_power(lvl_id) - 1.6) > 0.001:
		failures.append("level 3 skill power wrong: %.2f" % RunState.skill_power(lvl_id))
	if RunState.skill_cd_now(lvl_id) >= RunState.skill_cd(lvl_id):
		failures.append("skill level did not reduce cooldown")
	var maxed: Array = RunState.roll_skill_choices(3)
	if maxed.has(lvl_id):
		failures.append("maxed skill still offered as upgrade")

	# 13. Born skill slots: floor norm, class tendency, mutation, hard cap.
	RunState.debug_force_slots = -1
	RunState.mutation_chance = 0.0
	RunState.heavy_mutation_chance = 0.0
	RunState.start_run("lich", 1)
	if RunState.born_slots != 1 or RunState.skills.size() != 1:
		failures.append("floor 1 lich capacity wrong: born %d skills %d" % [RunState.born_slots, RunState.skills.size()])
	RunState.start_run("lich", 40)
	if RunState.born_slots != 3:
		failures.append("floor 40 lich born slots %d (expected 3)" % RunState.born_slots)
	RunState.start_run("sorcerer", 40)
	if RunState.born_slots != 4:
		failures.append("floor 40 sorcerer born slots %d (expected 4)" % RunState.born_slots)
	RunState.start_run("berserker", 1)
	if RunState.born_slots != 1:
		failures.append("floor 1 berserker born slots %d (expected 1)" % RunState.born_slots)
	RunState.mutation_chance = 1.0
	RunState.heavy_mutation_chance = 0.0
	RunState.start_run("lich", 1)
	if RunState.slot_bonus != 1 or RunState.born_slots != 2:
		failures.append("mutation +1 wrong: bonus %d born %d" % [RunState.slot_bonus, RunState.born_slots])
	if RunState.skills.size() != 2 or RunState.skill_slot_count() != 2:
		failures.append("mutated mortal start wrong: %d skills, %d slots" % [RunState.skills.size(), RunState.skill_slot_count()])
	RunState.mutation_chance = 0.0
	RunState.heavy_mutation_chance = 1.0
	RunState.start_run("knight", 1)
	if RunState.slot_bonus != 2 or RunState.born_slots != 3 or RunState.skills.size() != 3:
		failures.append("heavy mutation wrong: bonus %d born %d skills %d" % [RunState.slot_bonus, RunState.born_slots, RunState.skills.size()])
	for sid in RunState.skills:
		if RunState.skill_school(str(sid)) != "iron":
			failures.append("starting skill not from class school: " + str(sid))
	RunState.heavy_mutation_chance = 0.0
	# Buttons are exactly the born count: no third skill can ever be learned with 2 buttons.
	RunState.debug_force_slots = 2
	RunState.set_bearer("lich")
	RunState.reset()
	if RunState.skill_slot_count() != 2:
		failures.append("two-button mortal has %d buttons" % RunState.skill_slot_count())
	var pool_two: Array = RunState.class_start_pool()
	if not pool_two.is_empty():
		if not RunState.learn_skill(str(pool_two[0])):
			failures.append("second skill could not fill the second born button")
	if RunState.skills.size() != 2:
		failures.append("two-button mortal holds %d skills" % RunState.skills.size())
	if not pool_two.is_empty() and RunState.learn_skill(str(pool_two[1 % pool_two.size()])):
		failures.append("learned a third skill with only two born buttons")
	RunState.debug_force_slots = -1                                                         
	RunState.set_bearer("lich")
	RunState.reset()
	var cap_before: int = RunState.born_slots
	RunState.ring_level = RunState.RING_MAX_LEVEL
	if RunState.skill_slot_count() > cap_before:
		failures.append("ring exceeded born slot cap: %d > %d" % [RunState.skill_slot_count(), cap_before])
	RunState.set_bearer("lich")
	RunState.reset()

	# 14. Party looks: random classes, 1-2 skills each, every look different.
	RunState.party_mutation_chance = 0.0
	RunState.start_run("lich", 100)
	var four: Array = RunState.alive_party()
	if four.size() != 4:
		failures.append("floor 100 party %d (expected 4)" % four.size())
	var seen_classes := {}
	var seen_sprites := {}
	for m in four:
		seen_classes[str(m.get("class_id", ""))] = true
		seen_sprites[str(m.get("sprite", ""))] = true
		if not ResourceLoader.exists(str(m.get("sprite", ""))):
			failures.append("companion look missing: " + str(m.get("sprite", "")))
		var sk: Array = m.get("skills", [])
		if sk.is_empty() or sk.size() > 2:
			failures.append("companion skill count wrong: %d" % sk.size())
		for sid in sk:
			if not RunState.SKILLS.has(str(sid)):
				failures.append("companion has unknown skill " + str(sid))
	if seen_classes.size() != 4:
		failures.append("companion classes not distinct: %d" % seen_classes.size())
	if seen_sprites.size() != 4:
		failures.append("companion looks not distinct: %d" % seen_sprites.size())

	# 15. New enemy abilities and the two new bosses.
	RunState.set_bearer("lich")
	RunState.reset()
	var censer = load("res://scenes/Enemy.tscn").instantiate()
	censer.position = Vector2(360, 300)
	add_child(censer)
	censer.setup(40.0, 8.0, 95.0, Color(0.5, 0.9, 0.6), "Censer Wraith")
	await tree.physics_frame
	censer._drop_cloud(p)
	await tree.process_frame
	var hazards: Array = get_tree().get_nodes_in_group("hazard")
	if hazards.size() < 1:
		failures.append("censer wraith did not drop a smoke cloud")
	for h in hazards:
		h.queue_free()
	var ballista = load("res://scenes/Enemy.tscn").instantiate()
	ballista.position = Vector2(360, 300)
	add_child(ballista)
	ballista.setup(46.0, 19.0, 42.0, Color(0.85, 0.8, 0.68), "Bone Ballista")
	await tree.physics_frame
	ballista._fire_heavy(Vector2.RIGHT)
	await tree.process_frame
	ballista.queue_free()
	censer.queue_free()
	await tree.process_frame
	for bk in ["tyrant", "widow"]:
		var nb = load("res://scenes/Boss.tscn").instantiate()
		nb.position = Vector2(360, 220)
		add_child(nb)
		nb.setup(500.0, 12.0, 65.0, str(bk))
		await tree.physics_frame
		await tree.physics_frame
		if nb.boss_name == "" or nb.sprite == null or nb.sprite.texture == null:
			failures.append("new boss broken: " + str(bk))
		nb.queue_free()
		await tree.process_frame
	for extra in get_tree().get_nodes_in_group("enemy"):
		extra.queue_free()
	RunState.pending_skill_picks = 0
	RunState.pending_boon_picks = 0
	await tree.process_frame

	SaveManager.echo_skill = ""
	p.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("GRAND_TEST_PASS floors=100 acts=5 bosses=7 relics=16 items=5 bearers=12 enemies=15 looks=36")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("GRAND_TEST_FAIL")
		tree.quit(1)
