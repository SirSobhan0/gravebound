extends Node2D

# Random bearers, their schools/starting skills, stat sets and boon modifiers.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.crit_chance = -10.0
	RunState.mutation_chance = 0.0
	RunState.heavy_mutation_chance = 0.0
	RunState.party_mutation_chance = 0.0
	RunState.reset()

	# 1. Nine bearers, each with a real starting skill from their own school.
	if RunState.BEARERS.size() != 12:
		failures.append("bearer count %d (expected 12)" % RunState.BEARERS.size())
	for id in RunState.BEARER_ORDER:
		if not RunState.BEARERS.has(id):
			failures.append("order lists unknown bearer " + str(id))
			continue
		var d: Dictionary = RunState.BEARERS[id]
		var start: String = str(d.get("start_skill", ""))
		if not RunState.SKILLS.has(start):
			failures.append("bearer %s start skill missing: %s" % [str(id), start])
		elif RunState.skill_school(start) != str(d.get("school", "")):
			failures.append("bearer %s start skill not in its school" % str(id))

	# 2. Lich: neutral, one skill.
	var p = load("res://scenes/Player.tscn").instantiate()
	add_child(p)
	await tree.process_frame
	if absf(p.max_health_value() - 100.0) > 0.01:
		failures.append("lich hp wrong: %.1f" % p.max_health_value())
	if absf(p.base_attack() - 20.0) > 0.01:
		failures.append("lich attack wrong: %.2f" % p.base_attack())
	if RunState.skills.size() != 1 or str(RunState.skills[0]) != "bone_bolt":
		failures.append("lich did not start with bone_bolt: " + str(RunState.skills))
	if RunState.skill_slot_count() != 1:
		failures.append("ring level 1 should allow one slot")
	p.queue_free()
	await tree.process_frame

	# 3. Knight: +30 HP, +4 attack, -15% damage taken, 8% slower.
	RunState.set_bearer("knight")
	var k = load("res://scenes/Player.tscn").instantiate()
	add_child(k)
	await tree.process_frame
	if absf(k.max_health_value() - 130.0) > 0.01:
		failures.append("knight hp wrong: %.1f" % k.max_health_value())
	if absf(k.base_attack() - 24.0) > 0.01:
		failures.append("knight attack wrong: %.2f" % k.base_attack())
	if absf(RunState.damage_taken_mult - 0.85) > 0.001:
		failures.append("knight damage_taken_mult wrong: %.3f" % RunState.damage_taken_mult)
	if absf(RunState.move_mult - 0.92) > 0.001:
		failures.append("knight move_mult wrong: %.3f" % RunState.move_mult)
	var hp0: float = k.health
	k.take_damage(10.0, "enemy")
	var taken: float = hp0 - k.health
	if absf(taken - 8.5) > 0.05:
		failures.append("knight damage reduction wrong: %.2f (expected 8.5)" % taken)
	k.queue_free()
	await tree.process_frame

	# 4. Pyromancer: 85 HP, 18 attack, +30% skill power; ember start skill casts.
	RunState.set_bearer("pyromancer")
	var py = load("res://scenes/Player.tscn").instantiate()
	add_child(py)
	await tree.process_frame
	if absf(py.max_health_value() - 85.0) > 0.01:
		failures.append("pyromancer hp wrong: %.1f" % py.max_health_value())
	if absf(py.base_attack() - 18.0) > 0.01:
		failures.append("pyromancer attack wrong: %.2f" % py.base_attack())
	if absf(RunState.spell_mult - 1.3) > 0.001:
		failures.append("pyromancer spell_mult wrong: %.3f" % RunState.spell_mult)
	if RunState.skills.size() != 1 or str(RunState.skills[0]) != "ember_bolt":
		failures.append("pyromancer start skill wrong: " + str(RunState.skills))
	py.facing = Vector2.RIGHT
	py.cast_skill(0)
	await tree.physics_frame
	var projs = get_tree().get_nodes_in_group("projectile")
	if projs.is_empty():
		failures.append("pyromancer ember bolt did not spawn")
	else:
		var expected: float = 18.0 * 1.3 * 1.3
		if absf(float(projs[0].damage) - expected) > 0.1:
			failures.append("ember bolt damage %.2f (expected %.2f)" % [float(projs[0].damage), expected])
	for pr in projs:
		pr.queue_free()
	await tree.process_frame
	py.queue_free()
	await tree.process_frame

	# 5. Rogue: fast, crits, stronger blink.
	RunState.set_bearer("rogue")
	if absf(RunState.move_mult - 1.15) > 0.001:
		failures.append("rogue move_mult wrong: %.3f" % RunState.move_mult)
	if absf(RunState.attack_cd_mult - 0.88) > 0.001:
		failures.append("rogue attack_cd_mult wrong: %.3f" % RunState.attack_cd_mult)
	if absf(RunState.crit_bonus - 0.08) > 0.001:
		failures.append("rogue crit_bonus wrong: %.3f" % RunState.crit_bonus)
	if absf(RunState.blink_mult - 1.2) > 0.001:
		failures.append("rogue blink_mult wrong: %.3f" % RunState.blink_mult)
	var r = load("res://scenes/Player.tscn").instantiate()
	add_child(r)
	await tree.process_frame
	if absf(r.max_health_value() - 85.0) > 0.01:
		failures.append("rogue hp wrong: %.1f" % r.max_health_value())
	r.queue_free()
	await tree.process_frame

	# 6. Every bearer starts with exactly one skill.
	for id in RunState.BEARER_ORDER:
		RunState.set_bearer(str(id))
		if RunState.skills.size() != 1:
			failures.append("bearer %s starts with %d skills" % [str(id), RunState.skills.size()])

	# 7. Random bearer roll returns valid, varied ids.
	var seen := {}
	for i in range(160):
		var rid: String = RunState.roll_bearer()
		if not RunState.BEARERS.has(rid):
			failures.append("roll_bearer returned unknown id " + rid)
		seen[rid] = true
	if seen.size() < 4:
		failures.append("random bearer only produced %d distinct classes" % seen.size())

	# 8. BearerSelect reveals one random mortal (no choice cards).
	var bs = load("res://scenes/BearerSelect.tscn").instantiate()
	add_child(bs)
	await tree.process_frame
	if bs.buttons.size() != 1:
		failures.append("bearer reveal has %d buttons (expected 1)" % bs.buttons.size())
	if not RunState.BEARERS.has(bs.bearer_id):
		failures.append("revealed bearer invalid: " + str(bs.bearer_id))
	if RunState.skills.size() != 1:
		failures.append("revealed bearer did not learn exactly one skill")
	bs.queue_free()
	await tree.process_frame

	# 9. Boons: Bone Plating, Glass Cannon, Corpse Tithe, keening crits, echo.
	RunState.set_bearer("lich")
	RunState.add_boon("bone_plating")
	if absf(RunState.damage_taken_mult - 0.93) > 0.001:
		failures.append("bone_plating mult wrong: %.3f" % RunState.damage_taken_mult)
	RunState.add_boon("glass_cannon")
	if absf(RunState.damage_dealt_mult - 1.4) > 0.001:
		failures.append("glass_cannon dealt wrong: %.3f" % RunState.damage_dealt_mult)
	if RunState.add_boon("glass_cannon"):
		failures.append("glass_cannon stacked past its limit")
	RunState.add_boon("corpse_tithe")
	if absf(RunState.kill_heal - 3.0) > 0.001:
		failures.append("corpse_tithe kill_heal wrong: %.2f" % RunState.kill_heal)
	RunState.add_boon("keen_eye")
	if absf(RunState.crit_bonus - 0.06) > 0.001:
		failures.append("keen_eye crit_bonus wrong: %.3f" % RunState.crit_bonus)
	RunState.add_boon("arcane_echo")
	if absf(RunState.arcane_echo_chance - 0.2) > 0.001:
		failures.append("arcane_echo chance wrong: %.3f" % RunState.arcane_echo_chance)

	var g = load("res://scenes/Player.tscn").instantiate()
	add_child(g)
	await tree.process_frame
	g.health = 50.0
	Combat.add_souls(1)
	if g.health <= 50.0:
		failures.append("corpse_tithe did not heal on kill")
	var enemy = load("res://scenes/Enemy.tscn").instantiate()
	enemy.position = g.position + Vector2(34, 0)
	add_child(enemy)
	enemy.setup(200.0, 5.0, 0.0)
	await tree.physics_frame
	await tree.physics_frame
	g.facing = Vector2.RIGHT
	g.attack()
	var dealt: float = 200.0 - enemy.health
	if absf(dealt - 28.0) > 1.0:
		failures.append("glass_cannon melee damage wrong: %.1f (expected 28)" % dealt)
	enemy.queue_free()
	g.queue_free()
	await tree.process_frame

	RunState.set_bearer("lich")
	RunState.reset()
	if failures.is_empty():
		print("BEARER_TEST_PASS bearers=12 schools=8 random=ok")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("BEARER_TEST_FAIL")
		tree.quit(1)
