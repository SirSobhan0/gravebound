extends Node2D

# Boon stacks and caps, skill effects by branch, minion caps, room types and
# the reward screens.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()

	RunState.debug_force_slots = 6
	RunState.debug_open_slots = 6
	RunState.reset()
	SaveManager.max_health_bonus = 0
	SaveManager.attack_bonus = 0
	SaveManager.spell_damage_bonus = 1.0
	SaveManager.minion_health_bonus = 1.0
	SaveManager.soul_gain_bonus = 1.0
	SaveManager.essence_gain_bonus = 1.0
	SaveManager.movement_bonus = 0.0
	SaveManager.crit_chance = -10.0
	if RunState.minion_cap != 2:
		failures.append("default minion cap != 2")

	# 1. Boons stack up to their limits and never past.
	RunState.add_boon("twin_bolt")
	RunState.add_boon("twin_bolt")
	RunState.add_boon("bone_splinter")
	if RunState.bolt_extra != 2:
		failures.append("twin_bolt did not add 2 extra bolts")
	if absf(RunState.melee_mult - 1.25) > 0.001:
		failures.append("bone_splinter melee_mult wrong")
	if RunState.add_boon("twin_bolt"):
		failures.append("boon exceeded its stack limit")
	if RunState.boon_stacks("twin_bolt") != 2:
		failures.append("twin_bolt stack count wrong")
	if RunState.boon_max("glass_cannon") != 1:
		failures.append("glass_cannon should be unique (max 1)")
	if RunState.available_ids().has("twin_bolt"):
		failures.append("maxed twin_bolt still offered")
	if RunState.available_ids().is_empty():
		failures.append("boon pool empty")
	var rolled: Array = RunState.roll_boon_choices(3)
	if rolled.size() != 3:
		failures.append("roll_boon_choices returned %d" % rolled.size())
	for rid in rolled:
		if not RunState.BOONS.has(rid):
			failures.append("rolled unknown boon " + str(rid))

	var player = load("res://scenes/Player.tscn").instantiate()
	player.position = Vector2(100, 300)
	add_child(player)
	await tree.physics_frame

	# 2. Bone bolt: twin_bolt turns one shard into three.
	player.facing = Vector2.RIGHT
	player.cast_skill(0)
	await tree.physics_frame
	var bolts: int = get_tree().get_nodes_in_group("projectile").size()
	if bolts < 3:
		failures.append("twin_bolt cast spawned %d projectiles" % bolts)
	for p in get_tree().get_nodes_in_group("projectile"):
		p.queue_free()
	await tree.process_frame

	# 3. Melee mult from Bone Splinter: 20 * 1.25 = 25.
	var enemy = load("res://scenes/Enemy.tscn").instantiate()
	enemy.position = player.position + Vector2(34, 0)
	add_child(enemy)
	enemy.setup(200.0, 5.0, 0.0)
	await tree.physics_frame
	await tree.physics_frame
	player.facing = Vector2.RIGHT
	player.attack()
	var dealt: float = 200.0 - enemy.health
	if absf(dealt - 25.0) > 1.0:
		failures.append("melee mult wrong: %.1f (expected 25)" % dealt)
	enemy.queue_free()
	await tree.process_frame

	# 4. Scattershot: three shards, its own cooldown.
	RunState.set_bearer("lich")
	RunState.reset()
	SaveManager.crit_chance = -10.0
	if not RunState.learn_skill("scattershot"):
		failures.append("learn_skill scattershot failed")
	player.facing = Vector2.RIGHT
	var slot: int = RunState.skills.find("scattershot")
	if slot < 0:
		failures.append("scattershot not in loadout")
	else:
		player.cast_skill(slot)
		await tree.physics_frame
		if get_tree().get_nodes_in_group("projectile").size() != 3:
			failures.append("scattershot did not fire 3 shards")
	for p in get_tree().get_nodes_in_group("projectile"):
		p.queue_free()
	await tree.process_frame

	# 5. Bone lance pierces two lined-up enemies.
	if not RunState.learn_skill("bone_lance"):
		failures.append("learn_skill bone_lance failed")
	var e1 = load("res://scenes/Enemy.tscn").instantiate()
	e1.position = Vector2(230, 300)
	add_child(e1)
	e1.setup(100.0, 5.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	var e2 = load("res://scenes/Enemy.tscn").instantiate()
	e2.position = Vector2(310, 300)
	add_child(e2)
	e2.setup(100.0, 5.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	player.facing = Vector2.RIGHT
	slot = RunState.skills.find("bone_lance")
	if slot < 0:
		failures.append("bone_lance not in loadout")
	else:
		player.cast_skill(slot)
		for i in range(30):
			await tree.physics_frame
		if e1.health >= 100.0:
			failures.append("lance did not hit first enemy")
		if e2.health >= 100.0:
			failures.append("lance did not pierce to second enemy")
	for p in get_tree().get_nodes_in_group("projectile"):
		p.queue_free()
	e1.queue_free()
	e2.queue_free()
	await tree.process_frame

	# 6. Blood nova heals a share of the damage it deals.
	RunState.set_bearer("wretch")
	RunState.reset()
	SaveManager.crit_chance = -10.0
	if not RunState.learn_skill("blood_nova"):
		failures.append("learn_skill blood_nova failed")
	var near = load("res://scenes/Enemy.tscn").instantiate()
	near.position = Vector2(160, 300)
	add_child(near)
	near.setup(500.0, 1.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	player.health = 50.0
	slot = RunState.skills.find("blood_nova")
	if slot < 0:
		failures.append("blood_nova not in loadout")
	else:
		player.cast_skill(slot)
		if player.health <= 50.0:
			failures.append("blood nova did not heal")
		if near.health >= 500.0:
			failures.append("blood nova did not damage")
	near.queue_free()
	await tree.process_frame

	# 7. Summons: bone host raises two, the cap holds, sacrifice trades one for health.
	RunState.set_bearer("lich")
	RunState.reset()
	SaveManager.crit_chance = -10.0
	for sk in ["raise_skeleton", "bone_host", "bone_colossus"]:
		if not RunState.learn_skill(sk):
			failures.append("learn_skill failed: " + sk)
	slot = RunState.skills.find("bone_host")
	player.cast_skill(slot)
	await tree.process_frame
	var minions: int = get_tree().get_nodes_in_group("minion").size()
	if minions != 2:
		failures.append("bone host raised %d minions" % minions)
	player.cast_skill(slot)
	await tree.process_frame
	if get_tree().get_nodes_in_group("minion").size() != 2:
		failures.append("minion cap not enforced: %d" % get_tree().get_nodes_in_group("minion").size())
	player.health = maxf(10.0, player.max_health_value() - 60.0)
	var hp_before: float = player.health
	player.sacrifice_minion()
	await tree.process_frame
	if player.health <= hp_before:
		failures.append("sacrifice did not heal")
	if get_tree().get_nodes_in_group("minion").size() != 1:
		failures.append("sacrifice did not consume a minion")
	slot = RunState.skills.find("bone_colossus")
	player.cast_skill(slot)
	await tree.process_frame
	var kinds: Array = []
	for m in get_tree().get_nodes_in_group("minion"):
		kinds.append(str(m.kind))
		if str(m.kind) == "Bone Colossus" and absf(m.max_health - 130.0) > 0.1:
			failures.append("colossus hp wrong: %.1f" % m.max_health)
	if not kinds.has("Bone Colossus"):
		failures.append("bone colossus not raised: " + str(kinds))
	for m in get_tree().get_nodes_in_group("minion"):
		m.queue_free()
	await tree.process_frame

	# 8. Room types across seeds.
	var types := {}
	for f in [1, 2, 3]:
		for s in range(12000, 12040):
			var data = RoomGenerator.generate_floor(f, s)
			for r in data.get("rooms", []):
				types[str(r.get("type", ""))] = true
	for needed in ["start", "combat", "elite", "shrine", "treasure", "altar", "library", "cursed", "boss"]:
		if not types.has(needed):
			failures.append("room type never generated: " + needed)

	# 9. Elite stats.
	var elite = load("res://scenes/Enemy.tscn").instantiate()
	add_child(elite)
	elite.setup(100.0, 10.0, 100.0, Color(1, 1, 1), "Hollow Husk", true)
	if not elite.elite:
		failures.append("elite flag not applied")
	if absf(elite.max_health - 220.0) > 1.0:
		failures.append("elite hp wrong: %.1f" % elite.max_health)
	if elite.scale.x <= 1.1:
		failures.append("elite scale not applied")
	elite.queue_free()

	# 10. Shrine waits for interaction; treasure has traps and a chest.
	RunState.reset()
	var room = load("res://scenes/Room.tscn").instantiate()
	add_child(room)
	room.setup({"index": 0, "is_boss": false, "type": "shrine", "enemy_count": 0, "enemy_theme": 0}, 1)
	await tree.process_frame
	await tree.process_frame
	if room.door_open:
		failures.append("shrine door opened before interaction")
	var heal_target = load("res://scenes/Player.tscn").instantiate()
	heal_target.position = Vector2(200, 200)
	add_child(heal_target)
	await tree.process_frame
	heal_target.health = 30.0
	room._on_shrine_touch(heal_target)
	if heal_target.health <= 30.0:
		failures.append("shrine did not heal")
	await tree.process_frame
	if not room.door_open:
		failures.append("shrine door did not open after interaction")
	heal_target.queue_free()
	room.queue_free()
	await tree.process_frame

	var troom = load("res://scenes/Room.tscn").instantiate()
	add_child(troom)
	troom.setup({"index": 2, "is_boss": false, "type": "treasure", "enemy_count": 0, "enemy_theme": 0}, 2)
	await tree.process_frame
	if troom.spikes.size() < 1:
		failures.append("floor 2 treasure room has no traps")
	if troom.chest_sprite == null:
		failures.append("treasure room has no chest")
	troom.queue_free()
	await tree.process_frame

	# 11. Reward screens build with real choices.
	var boon_scene = load("res://scenes/BoonSelect.tscn").instantiate()
	add_child(boon_scene)
	await tree.process_frame
	if boon_scene.choices.size() != 3:
		failures.append("BoonSelect offered %d boons" % boon_scene.choices.size())
	boon_scene.queue_free()
	await tree.process_frame

	var draft = load("res://scenes/SpellSelect.tscn").instantiate()
	draft.overlay_mode = false
	add_child(draft)
	await tree.process_frame
	if draft.cards.size() != 3:
		failures.append("SpellSelect offered %d skills" % draft.cards.size())
	for sid in draft.choices:
		if RunState.skill_school(str(sid)) != RunState.bearer_school():
			failures.append("SpellSelect offered a foreign branch: " + str(sid))
	draft.queue_free()
	await tree.process_frame

	player.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("COMPLEXITY_TEST_PASS")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("COMPLEXITY_TEST_FAIL")
		tree.quit(1)
