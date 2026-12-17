extends Node2D

# Skill branch variants, minion follow/party behaviour, mute and the help overlay.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.crit_chance = -10.0
	RunState.set_bearer("lich")
	RunState.debug_force_slots = 6
	RunState.debug_open_slots = 6
	RunState.reset()

	for f in ["human.png", "icon_volley.png", "icon_rend.png", "icon_colossus.png", "minion_skeleton.png"]:
		if not ResourceLoader.exists("res://assets/" + f):
			failures.append("missing asset " + f)

	# 1. Seven schools, each with a real branch to draft from.
	var schools := {}
	for id in RunState.SKILLS.keys():
		var school: String = str(RunState.SKILLS[id].get("school", ""))
		schools[school] = int(schools.get(school, 0)) + 1
	if schools.size() != 8:
		failures.append("school count %d (expected 8)" % schools.size())
	for school in ["bone", "blood", "iron", "ember", "shadow", "hunt", "holy", "ring"]:
		if int(schools.get(school, 0)) < 5:
			failures.append("school %s only has %d skills" % [school, int(schools.get(school, 0))])

	var p = load("res://scenes/Player.tscn").instantiate()
	p.position = Vector2(100, 300)
	add_child(p)
	await tree.physics_frame

	# 2. Grave Volley: five shards in a fan.
	RunState.learn_skill("grave_volley")
	var slot: int = RunState.skills.find("grave_volley")
	if slot < 0:
		failures.append("grave_volley not learned")
	else:
		p.facing = Vector2.RIGHT
		p.cast_skill(slot)
		await tree.physics_frame
		var count: int = get_tree().get_nodes_in_group("projectile").size()
		if count != 5:
			failures.append("grave volley spawned %d projectiles" % count)
	for pr in get_tree().get_nodes_in_group("projectile"):
		pr.queue_free()
	await tree.process_frame

	# 3. Soul Rend: hits the nearest enemy only, heals a share, no target = no heal.
	RunState.learn_skill("soul_rend")
	slot = RunState.skills.find("soul_rend")
	var near = load("res://scenes/Enemy.tscn").instantiate()
	near.position = Vector2(180, 300)
	add_child(near)
	near.setup(200.0, 1.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	var far = load("res://scenes/Enemy.tscn").instantiate()
	far.position = Vector2(350, 300)
	add_child(far)
	far.setup(200.0, 1.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	p.health = 40.0
	if slot >= 0:
		p.cast_skill(slot)
	var dealt: float = 200.0 - near.health
	if absf(dealt - 52.0) > 0.5:
		failures.append("soul rend damage %.1f (expected 52)" % dealt)
	if far.health < 200.0:
		failures.append("soul rend hit a non-nearest enemy")
	if p.health <= 40.0:
		failures.append("soul rend did not heal")
	p.health = 40.0
	near.position = Vector2(900, 900)
	far.position = Vector2(950, 900)
	if slot >= 0:
		p.cast_skill(slot)
	if absf(p.health - 40.0) > 0.01:
		failures.append("soul rend healed with no target in range")
	near.queue_free()
	far.queue_free()
	await tree.process_frame

	# 4. Grave Colossus: one heavy minion, obeys the minion cap.
	RunState.learn_skill("bone_colossus")
	slot = RunState.skills.find("bone_colossus")
	if slot < 0:
		failures.append("bone_colossus not learned")
	else:
		p.cast_skill(slot)
		await tree.process_frame
		var mins = get_tree().get_nodes_in_group("minion")
		if mins.size() != 1:
			failures.append("colossus count %d" % mins.size())
		else:
			var m = mins[0]
			if str(m.kind) != "Bone Colossus":
				failures.append("colossus kind wrong: " + str(m.kind))
			if absf(m.max_health - 130.0) > 0.1:
				failures.append("colossus hp %.1f" % m.max_health)
			if absf(m.damage - 22.0) > 0.1:
				failures.append("colossus damage %.1f" % m.damage)
			if m.sprite == null or m.sprite.scale.x < 1.4:
				failures.append("colossus sprite not scaled")
		p.cast_skill(slot)
		await tree.process_frame
		p.cast_skill(slot)
		await tree.process_frame
		if get_tree().get_nodes_in_group("minion").size() != 2:
			failures.append("colossus ignored the default minion cap: %d" % get_tree().get_nodes_in_group("minion").size())
	for m2 in get_tree().get_nodes_in_group("minion"):
		m2.queue_free()
	await tree.process_frame

	# 5. Party: companions spawn with the floor, follow and can die.
	RunState.set_bearer("knight")
	RunState.mutation_chance = 0.0
	RunState.heavy_mutation_chance = 0.0
	RunState.party_mutation_chance = 0.0
	RunState.reset()
	RunState.build_party(30)
	if RunState.alive_party().size() != 2:
		failures.append("party roster wrong: %d" % RunState.alive_party().size())
	RoomGenerator.next_floor_index = 30
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(30, 4242)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.physics_frame
	await tree.process_frame
	var party_nodes = get_tree().get_nodes_in_group("party")
	if party_nodes.size() != 2:
		failures.append("floor spawned %d companions (expected 2)" % party_nodes.size())
	var looks := {}
	for ally in party_nodes:
		if ally.sprite == null or ally.sprite.texture == null:
			failures.append("party sprite missing")
			break
		looks[str(ally.sprite.texture.resource_path)] = true
	if party_nodes.size() > 1 and looks.size() != party_nodes.size():
		failures.append("party looks not unique: %d/%d" % [looks.size(), party_nodes.size()])
	if party_nodes.size() > 0:
		var victim = party_nodes[0]
		victim.take_damage(9999.0, "enemy")
		await tree.process_frame
		if RunState.alive_party().size() != 1:
			failures.append("party death not recorded: %d alive" % RunState.alive_party().size())
	floor_node.queue_free()
	await tree.process_frame

	# 6. Pause menu mute button toggles Sfx.muted and its label.
	if Sfx.muted:
		Sfx.toggle_mute()
	var pm = load("res://scenes/PauseMenu.tscn").instantiate()
	add_child(pm)
	await tree.process_frame
	if pm.mute_btn == null:
		failures.append("pause menu mute button missing")
	else:
		pm._on_mute()
		if not Sfx.muted:
			failures.append("mute button did not mute")
		if pm.mute_btn.text != "Sound: Off":
			failures.append("mute button label wrong: " + pm.mute_btn.text)
		pm._on_mute()
		if Sfx.muted:
			failures.append("mute button did not unmute")
	pm.queue_free()
	await tree.process_frame

	# 7. Help overlay opens from the hub and closes again.
	var hub = load("res://scenes/Hub.tscn").instantiate()
	add_child(hub)
	await tree.process_frame
	hub._on_help_pressed()
	await tree.process_frame
	if hub.help_menu == null:
		failures.append("help overlay did not open")
	else:
		hub.help_menu._close()
		await tree.process_frame
		await tree.process_frame
		if hub.help_menu != null and is_instance_valid(hub.help_menu):
			failures.append("help overlay did not close")
	hub.queue_free()
	p.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("VARIANTS_TEST_PASS skills=%d schools=%d party=ok mute=ok help=ok" % [RunState.SKILLS.size(), schools.size()])
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("VARIANTS_TEST_FAIL")
		tree.quit(1)
