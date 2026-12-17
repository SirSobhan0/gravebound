extends Node2D

func _ready() -> void:
	var tree = get_tree()
	var failures: Array[String] = []
	SaveManager.begin_test_save()

	# 1. every asset resolves and loads
	var names := ["human.png", "class_knight.png", "class_necromancer.png", "class_sorcerer.png", "class_berserker.png", "adv_00.png", "adv_17.png", "adv_35.png", "enemy_mirror.png", "enemy_summoner.png", "enemy_juggernaut.png", "enemy_censer.png", "enemy_ballista.png", "enemy_thrall.png", "boss_tyrant.png", "boss_widow.png", "lich.png", "enemy_husk.png", "enemy_bomber.png", "enemy_acolyte.png", "enemy_splitter.png", "boss_choir.png", "boss_devourer.png", "enemy_shambler.png", "enemy_warden.png", "enemy_stalker.png", "enemy_leech.png", "enemy_reaver.png", "minion_skeleton.png", "minion_archer.png", "boss_warden.png", "boss_sovereign.png", "boss_regent.png", "bolt.png", "orb.png", "arrow.png", "soul.png", "torch.png", "door_closed.png", "door_open.png", "pillar.png", "tombstone.png", "chest.png", "shrine.png", "trap.png", "icon_bolt.png", "icon_drain.png", "icon_raise.png", "icon_dash.png", "icon_heart.png", "icon_soul.png", "icon_essence.png", "icon_scattershot.png", "icon_lance.png", "icon_nova.png", "icon_siphon.png", "icon_host.png", "icon_archer.png", "emblem.png", "glow.png", "vignette.png", "room_bg_0.png", "room_bg_1.png", "room_bg_2.png", "room_bg_3.png", "room_bg_4.png", "dust.png"]
	for n in names:
		var p: String = "res://assets/" + str(n)
		if not ResourceLoader.exists(p):
			failures.append("missing asset " + n)
			continue
		var tex = load(p)
		if tex == null:
			failures.append("unloadable asset " + n)

	RunState.reset()
	SaveManager.max_health_bonus = 0
	SaveManager.attack_bonus = 0
	SaveManager.spell_damage_bonus = 1.0
	SaveManager.minion_health_bonus = 1.0
	SaveManager.soul_gain_bonus = 1.0
	SaveManager.essence_gain_bonus = 1.0
	SaveManager.movement_bonus = 0.0
	SaveManager.crit_chance = 0.0

	# 2. blink teleports through an enemy and grants i-frames
	var player = load("res://scenes/Player.tscn").instantiate()
	player.position = Vector2(200, 300)
	add_child(player)
	await tree.physics_frame
	var blocker = load("res://scenes/Enemy.tscn").instantiate()
	blocker.position = Vector2(270, 300)
	add_child(blocker)
	blocker.setup(100.0, 5.0, 0.0, Color(1, 1, 1), "Hollow Husk")
	await tree.physics_frame
	var hp0: float = player.health
	var x0: float = player.position.x
	player.facing = Vector2.RIGHT
	player.start_blink(Vector2.RIGHT)
	if player.position.x < x0 + 140.0:
		failures.append("blink did not move far enough: %.1f -> %.1f" % [x0, player.position.x])
	if player.position.x <= blocker.position.x:
		failures.append("blink did not pass through the enemy")
	if blocker.health >= 100.0:
		failures.append("blink strike did not damage enemy in path")
	if player.invuln <= 0.0:
		failures.append("blink granted no i-frames")
	player.take_damage(10.0, "enemy")
	if player.health < hp0:
		failures.append("damage went through blink i-frames")
	blocker.queue_free()
	await tree.process_frame

	# 3. crit: 100% crit chance, 1.6x melee damage
	SaveManager.crit_chance = 5.0
	var enemy = load("res://scenes/Enemy.tscn").instantiate()
	enemy.position = player.position + Vector2(34, 0)
	add_child(enemy)
	enemy.setup(100.0, 5.0, 0.0)
	await tree.physics_frame
	await tree.physics_frame
	player.facing = Vector2.RIGHT
	player.attack()
	if enemy.health >= 100.0:
		failures.append("melee attack did not hit enemy")
	var dealt: float = 100.0 - enemy.health
	if absf(dealt - 32.0) > 1.0:
		failures.append("crit damage wrong: %.1f (expected 32)" % dealt)
	SaveManager.crit_chance = 0.0
	enemy.queue_free()
	await tree.process_frame

	# 4. ranged enemy fires projectiles
	var shambler = load("res://scenes/Enemy.tscn").instantiate()
	shambler.position = Vector2(600, 300)
	add_child(shambler)
	shambler.setup(40.0, 8.0, 0.0, Color(1, 1, 1), "Ash Shambler")
	shambler.shoot_timer = 0.0
	for i in range(4):
		await tree.physics_frame
	if get_tree().get_nodes_in_group("projectile").size() < 1:
		failures.append("ranged enemy did not fire a projectile")
	for p in get_tree().get_nodes_in_group("projectile"):
		p.queue_free()
	shambler.queue_free()
	player.queue_free()
	await tree.process_frame

	# 5. boss kinds + boss bar
	for kind in ["warden", "sovereign", "regent"]:
		var boss = load("res://scenes/Boss.tscn").instantiate()
		add_child(boss)
		boss.setup(500.0, 20.0, 60.0, kind)
		if boss.kind != kind:
			failures.append("boss kind not applied: " + kind)
		if UIManager.boss_max != 500.0:
			failures.append("boss bar not set for " + kind)
		if boss.sprite and boss.sprite.texture == null:
			failures.append("boss sprite missing for " + kind)
		boss.take_damage(100.0, "player")
		if absf(UIManager.boss_health - 400.0) > 1.0:
			failures.append("boss bar did not update")
		boss.take_damage(9999.0, "projectile")
		await tree.process_frame
		boss.queue_free()
		await tree.process_frame

	# 6. maze room lock + door transition
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()
	await tree.process_frame
	RoomGenerator.next_floor_index = 1
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(1, 555)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await tree.physics_frame
	await tree.process_frame
	await tree.process_frame
	var rooms: Array = floor_node.floor_data.get("rooms", [])
	var start_room = floor_node.room_nodes.get(floor_node.current_index)
	if start_room == null:
		failures.append("start room not instantiated")
	else:
		if not start_room.door_open:
			failures.append("start room door did not open")
		var nb: Dictionary = rooms[floor_node.current_index].get("neighbors", {})
		var dir := ""
		for d in ["n", "e", "s", "w"]:
			if int(nb.get(d, -1)) >= 0:
				dir = d
				break
		if dir == "":
			failures.append("start room has no doors")
		else:
			var target: int = int(nb[dir])
			var target_data: Dictionary = rooms[target]
			start_room.exit_entered.emit(dir)
			await tree.process_frame
			if floor_node.current_index != target:
				failures.append("door did not move to neighbour room")
			else:
				var nroom = floor_node.room_nodes.get(target)
				if nroom == null:
					failures.append("neighbour room not built")
				else:
					if str(target_data.get("type", "")) == "combat" and not target_data.get("is_boss", false):
						if nroom.is_cleared():
							failures.append("combat room starts cleared")
						if nroom.door_open:
							failures.append("combat room door open while enemies alive")
						nroom.exit_entered.emit("n")
						await tree.process_frame
						if floor_node.current_index != target:
							failures.append("left room while enemies alive")
					for e in get_tree().get_nodes_in_group("enemy"):
						if e.get_parent() == nroom:
							e.take_damage(99999.0, "player")
					RunState.pending_skill_picks = 0
					RunState.pending_boon_picks = 0
					await tree.process_frame
					await tree.process_frame
					if nroom.interaction_needed and not nroom.interaction_done:
						if nroom.shrine_sprite != null:
							nroom._on_shrine_touch(floor_node.player)
						elif nroom.chest_sprite != null:
							nroom._on_chest_touch(floor_node.player)
						await tree.process_frame
					if not nroom.is_cleared():
						failures.append("neighbour room not clearable")
					if not nroom.door_open:
						failures.append("door did not open after clearing")
					# only the current room is visible/processing
					for idx in floor_node.room_nodes.keys():
						var r = floor_node.room_nodes[idx]
						var is_current: bool = int(idx) == floor_node.current_index
						if r.visible != is_current:
							failures.append("room visibility mismatch for room %d" % int(idx))
	floor_node.queue_free()
	await tree.process_frame

	# 7. menu scenes build without error
	for scene_path in ["res://scenes/Hub.tscn", "res://scenes/UpgradeMenu.tscn", "res://scenes/Win.tscn", "res://scenes/Lose.tscn", "res://scenes/BoonSelect.tscn", "res://scenes/SpellSelect.tscn", "res://scenes/PauseMenu.tscn", "res://scenes/BearerSelect.tscn", "res://scenes/HelpMenu.tscn"]:
		var ui = load(scene_path).instantiate()
		add_child(ui)
		await tree.process_frame
		if ui.get_child_count() < 2:
			failures.append("ui scene empty: " + scene_path)
		ui.queue_free()
		await tree.process_frame

	if failures.is_empty():
		print("POLISH_TEST_PASS assets=%d" % names.size())
		tree.quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("POLISH_TEST_FAIL")
		tree.quit(1)
