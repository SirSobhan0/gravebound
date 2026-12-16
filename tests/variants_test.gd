extends Node2D

# Tests for the three new spell variants, the mute toggle and the help overlay.

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	RunState.reset()
	SaveManager.crit_chance = -10.0

	for f in ["icon_volley.png", "icon_rend.png", "icon_colossus.png"]:
		if not ResourceLoader.exists("res://assets/" + f):
			failures.append("missing asset " + f)
	for slot in ["bolt", "drain", "summon"]:
		var n_options: int = RunState.spell_options(slot).size()
		if n_options != 4:
			failures.append("%s has %d variants (expected 4)" % [slot, n_options])

	var p = load("res://scenes/Player.tscn").instantiate()
	p.position = Vector2(100, 300)
	add_child(p)
	await tree.physics_frame

	# Grave Volley: five shards in a fan.
	RunState.set_spell("bolt", "grave_volley")
	p.facing = Vector2.RIGHT
	p.cast_spell(0)
	await tree.physics_frame
	var count: int = get_tree().get_nodes_in_group("projectile").size()
	if count != 5:
		failures.append("grave volley spawned %d projectiles" % count)
	for pr in get_tree().get_nodes_in_group("projectile"):
		pr.queue_free()
	await tree.process_frame

	# Soul Rend: hits the nearest enemy only and heals a share of the damage.
	RunState.set_spell("drain", "soul_rend")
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
	p.cast_spell(1)
	var dealt: float = 200.0 - near.health
	if absf(dealt - 52.0) > 0.5:
		failures.append("soul rend damage %.1f (expected 52)" % dealt)
	if far.health < 200.0:
		failures.append("soul rend hit a non-nearest enemy")
	if p.health <= 40.0:
		failures.append("soul rend did not heal")
	# Out of range: no target, no heal, no crash.
	p.health = 40.0
	near.position = Vector2(900, 900)
	far.position = Vector2(950, 900)
	p.cast_spell(1)
	if absf(p.health - 40.0) > 0.01:
		failures.append("soul rend healed with no target in range")
	near.queue_free()
	far.queue_free()
	await tree.process_frame

	# Grave Colossus: one heavy minion, obeys the minion cap.
	RunState.set_spell("summon", "bone_colossus")
	p.cast_spell(2)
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
	p.cast_spell(2)
	await tree.process_frame
	if get_tree().get_nodes_in_group("minion").size() != 2:
		failures.append("colossus did not respect default minion cap 2")
	for m2 in get_tree().get_nodes_in_group("minion"):
		m2.queue_free()
	await tree.process_frame

	# Pause menu mute button toggles Sfx.muted and its label.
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

	# Help overlay opens from the hub and closes again.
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
		print("VARIANTS_TEST_PASS spell_variants=12 mute=ok help=ok")
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("VARIANTS_TEST_FAIL")
		tree.quit(1)
