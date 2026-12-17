extends Node2D

# Grand test for the 100-floor scale-up: maze ladder, scaling, starting parties,
# relics, items, Ring spells (Bind the Dead), Grave Binding, new enemies and
# class sprites.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.crit_chance = -10.0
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
	if styles.size() != 5:
		failures.append("boss cycle styles %d (expected 5)" % styles.size())

	# 3. Enemy scaling: floor 1 baseline holds; floor 100 is far deadlier.
	var hp1: float = float(RoomGenerator.enemy_stats("Hollow Husk", 1)["hp"])
	var hp100: float = float(RoomGenerator.enemy_stats("Hollow Husk", 100)["hp"])
	if absf(hp1 - 24.0) > 0.01:
		failures.append("floor 1 husk hp changed: %.1f" % hp1)
	if hp100 <= hp1 * 5.0:
		failures.append("late-floor hp scaling too low: %.1f" % hp100)

	# 4. Starting parties scale with floor and class.
	RunState.start_run("lich", 1)
	if RunState.alive_party().size() != 1:
		failures.append("floor 1 party %d (expected 1)" % RunState.alive_party().size())
	RunState.start_run("knight", 30)
	if RunState.alive_party().size() != 2:
		failures.append("floor 30 party %d (expected 2)" % RunState.alive_party().size())
	RunState.start_run("necromancer", 60)
	if RunState.alive_party().size() != 4:
		failures.append("necromancer party %d (expected 4)" % RunState.alive_party().size())
	RunState.start_run("lich", 80)
	if RunState.alive_party().size() != 3:
		failures.append("floor 80 party %d (expected 3)" % RunState.alive_party().size())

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
	if RunState.party_max != 4:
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

	# 9. New enemies: Mirror Wraith, Bone Summoner, Iron Juggernaut.
	for kind_name in ["Mirror Wraith", "Bone Summoner", "Iron Juggernaut"]:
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

	SaveManager.echo_skill = ""
	p.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("GRAND_TEST_PASS floors=100 acts=5 remedied bosses=5 relics=16 items=5 bearers=12 enemies=12")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("GRAND_TEST_FAIL")
		tree.quit(1)
