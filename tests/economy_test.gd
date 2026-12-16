extends Node2D

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.essence = 5000
	SaveManager.save_game()

	var hub = load("res://scenes/Hub.tscn").instantiate()
	add_child(hub)
	await tree.process_frame
	if hub.essence_label.text != "Essence: 5000":
		failures.append("hub essence label initial: " + hub.essence_label.text)
	hub._on_upgrades_pressed()
	await tree.process_frame
	var menu = hub.menu
	if menu == null:
		failures.append("upgrade menu did not open")
	else:
		var cost1: int = SaveManager.upgrade_cost(1)
		menu._buy(1)  # Grave Strength
		await tree.process_frame
		if SaveManager.attack_bonus != 1:
			failures.append("attack upgrade not applied")
		if SaveManager.essence != 5000 - cost1:
			failures.append("essence after purchase %d != %d" % [SaveManager.essence, 5000 - cost1])
		if menu.essence_label.text != "Essence: %d" % SaveManager.essence:
			failures.append("menu essence label stale: " + menu.essence_label.text)
		var cost4: int = SaveManager.upgrade_cost(4)
		menu._buy(4)  # Soul Harvest
		await tree.process_frame
		if absf(SaveManager.soul_gain_bonus - 1.25) > 0.001:
			failures.append("soul upgrade not applied")
		if SaveManager.essence != 5000 - cost1 - cost4:
			failures.append("essence after second purchase %d" % SaveManager.essence)

		# upgrade caps: each track can be bought UPGRADE_MAX times, cost rises per level
		var first_cost: int = SaveManager.upgrade_cost(0)
		var levels_bought := 0
		for k in range(SaveManager.upgrade_max_level(0)):
			var c: int = SaveManager.upgrade_cost(0)
			var before: int = SaveManager.essence
			if not SaveManager.apply_upgrade(0):
				failures.append("could not buy level %d of upgrade 0" % (k + 1))
				break
			levels_bought += 1
			if SaveManager.essence != before - c:
				failures.append("upgrade cost mismatch at level %d" % k)
		if levels_bought != SaveManager.UPGRADE_MAX:
			failures.append("bought %d levels, expected %d" % [levels_bought, SaveManager.UPGRADE_MAX])
		if SaveManager.upgrade_cost(0) != first_cost + SaveManager.UPGRADE_MAX * SaveManager.UPGRADE_STEP:
			failures.append("upgrade cost did not rise with level: %d" % SaveManager.upgrade_cost(0))
		if not SaveManager.is_upgrade_maxed(0):
			failures.append("upgrade 0 not flagged maxed")
		if SaveManager.can_upgrade(0):
			failures.append("maxed upgrade still purchasable")
		var essence_before_refuse: int = SaveManager.essence
		if SaveManager.apply_upgrade(0):
			failures.append("apply_upgrade allowed beyond cap")
		if SaveManager.essence != essence_before_refuse:
			failures.append("essence changed on refused purchase")
		if SaveManager.max_health_bonus != SaveManager.UPGRADE_MAX:
			failures.append("max health bonus wrong after capping: %d" % SaveManager.max_health_bonus)
		menu._refresh()
		for row in menu.rows:
			if int(row["index"]) == 0:
				if row["btn"].text != "MAX":
					failures.append("menu button not showing MAX: " + row["btn"].text)
				if not row["btn"].disabled:
					failures.append("MAX button not disabled")
				if not row["name"].text.contains("Lv %d/%d" % [SaveManager.UPGRADE_MAX, SaveManager.UPGRADE_MAX]):
					failures.append("menu row does not show level: " + row["name"].text)

		menu._on_back_pressed()
		await tree.process_frame
		await tree.process_frame
		if hub.essence_label.text != "Essence: %d" % SaveManager.essence:
			failures.append("hub label after closing menu: " + hub.essence_label.text + " vs %d" % SaveManager.essence)
		if SaveManager.essence >= 5000:
			failures.append("essence was reset after closing menu: %d" % SaveManager.essence)

	var disk_essence: int = SaveManager.essence
	var disk_attack: int = SaveManager.attack_bonus
	var disk_soul: float = SaveManager.soul_gain_bonus
	var disk_level0: int = SaveManager.upgrade_level(0)
	SaveManager.essence = 9999
	SaveManager.attack_bonus = 0
	SaveManager.upgrade_levels = [0, 0, 0, 0, 0, 0, 0, 0]
	SaveManager.load_game()
	if SaveManager.essence != disk_essence:
		failures.append("essence not persisted: %d vs %d" % [SaveManager.essence, disk_essence])
	if SaveManager.attack_bonus != disk_attack or SaveManager.attack_bonus < 1:
		failures.append("attack bonus not persisted/applied: %d" % SaveManager.attack_bonus)
	if absf(SaveManager.soul_gain_bonus - disk_soul) > 0.001 or SaveManager.soul_gain_bonus < 1.25:
		failures.append("soul bonus not persisted/applied: %.2f" % SaveManager.soul_gain_bonus)
	if SaveManager.upgrade_level(0) != disk_level0 or disk_level0 != SaveManager.UPGRADE_MAX:
		failures.append("upgrade level not persisted: %d vs %d" % [SaveManager.upgrade_level(0), disk_level0])

	# player stats reflect meta upgrades
	RunState.reset()
	var player = load("res://scenes/Player.tscn").instantiate()
	player.position = Vector2(40, 300)
	add_child(player)
	await tree.process_frame
	if absf(player.base_attack() - (20.0 + float(SaveManager.attack_bonus) * 5.0)) > 0.01:
		failures.append("player attack does not include upgrade: %.2f" % player.base_attack())
	var expected_hp: float = 100.0 + float(SaveManager.max_health_bonus) * 20.0
	if absf(player.max_health_value() - expected_hp) > 0.01:
		failures.append("player max hp wrong: %.1f (expected %.1f)" % [player.max_health_value(), expected_hp])

	# soul gain upgrade applies on kill (10 base * 1.25 -> 13)
	Combat.run_souls = 0
	UIManager.souls = 0
	var enemy = load("res://scenes/Enemy.tscn").instantiate()
	enemy.position = Vector2(400, 300)
	add_child(enemy)
	enemy.setup(10.0, 5.0, 0.0)
	await tree.process_frame
	enemy.take_damage(999.0, "player")
	var gained: int = Combat.run_souls
	var expected_gain: int = int(round(10.0 * SaveManager.soul_gain_bonus * SaveManager.cycle_essence_mult()))
	if gained != expected_gain:
		failures.append("soul gain bonus not applied: %d (expected %d)" % [gained, expected_gain])

	# max health upgrade applies to a fresh player too
	var player2 = load("res://scenes/Player.tscn").instantiate()
	add_child(player2)
	await tree.process_frame
	if absf(player2.max_health_value() - expected_hp) > 0.01:
		failures.append("max health upgrade not applied: %.1f" % player2.max_health_value())
	player2.queue_free()
	hub.queue_free()
	player.queue_free()
	await tree.process_frame

	if failures.is_empty():
		print("ECONOMY_TEST_PASS essence_persisted upgrades_capped soul_bonus=%d" % gained)
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("ECONOMY_TEST_FAIL")
		tree.quit(1)
