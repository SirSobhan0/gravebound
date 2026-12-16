extends Node2D

# Bearer (class) baselines and the new boon modifiers.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	RunState.reset()

	# Lich is fully neutral.
	var p = load("res://scenes/Player.tscn").instantiate()
	add_child(p)
	await tree.process_frame
	if absf(p.max_health_value() - 100.0) > 0.01:
		failures.append("lich hp wrong: %.1f" % p.max_health_value())
	if absf(p.base_attack() - 20.0) > 0.01:
		failures.append("lich attack wrong: %.2f" % p.base_attack())
	p.queue_free()
	await tree.process_frame

	# Knight: +30 HP, +4 attack, -15% damage taken, 8% slower.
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

	# Pyromancer: 85 HP, 18 attack, +30% spell damage.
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
	py.facing = Vector2.RIGHT
	py.cast_spell(0)
	await tree.physics_frame
	var projs = get_tree().get_nodes_in_group("projectile")
	if projs.is_empty():
		failures.append("pyromancer bolt did not spawn")
	else:
		var expected: float = 18.0 * 1.3 * 1.25
		if absf(float(projs[0].damage) - expected) > 0.05:
			failures.append("pyromancer bolt damage %.2f (expected %.2f)" % [float(projs[0].damage), expected])
	for pr in projs:
		pr.queue_free()
	await tree.process_frame
	py.queue_free()
	await tree.process_frame

	# Rogue: 85 HP, faster, crits, stronger blink.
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

	# New boons: Bone Plating, Glass Cannon, Corpse Tithe.
	RunState.set_bearer("lich")
	SaveManager.crit_chance = -10.0
	RunState.add_boon("bone_plating")
	if absf(RunState.damage_taken_mult - 0.93) > 0.001:
		failures.append("bone_plating mult wrong: %.3f" % RunState.damage_taken_mult)
	RunState.add_boon("glass_cannon")
	if absf(RunState.damage_dealt_mult - 1.4) > 0.001:
		failures.append("glass_cannon dealt wrong: %.3f" % RunState.damage_dealt_mult)
	if absf(RunState.damage_taken_mult - 1.13) > 0.001:
		failures.append("glass_cannon taken wrong: %.3f" % RunState.damage_taken_mult)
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
	var ghp0: float = g.health
	g.health = 50.0
	Combat.add_souls(1)
	if g.health <= 50.0:
		failures.append("corpse_tithe did not heal on soul gain")
	if g.health > ghp0:
		failures.append("corpse_tithe overhealed")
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

	# BearerSelect scene: four cards.
	var bs = load("res://scenes/BearerSelect.tscn").instantiate()
	add_child(bs)
	await tree.process_frame
	if bs.buttons.size() != 4:
		failures.append("bearer select has %d cards (expected 4)" % bs.buttons.size())
	bs.queue_free()
	await tree.process_frame

	RunState.set_bearer("lich")
	RunState.reset()
	if failures.is_empty():
		print("BEARER_TEST_PASS bearers=4 boons=stacked")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("BEARER_TEST_FAIL")
		tree.quit(1)
