extends Node2D

var failures: Array[String] = []

func _ready() -> void:
	SaveManager.begin_test_save()
	var player = load("res://scenes/Player.tscn").instantiate()
	player.position = Vector2(300, 300)
	add_child(player)

	var enemy = load("res://scenes/Enemy.tscn").instantiate()
	enemy.position = Vector2(340, 300)
	add_child(enemy)
	enemy.setup(30.0, 5.0, 0.0, Color(1, 0.4, 0.4, 1.0))

	var souls_before: int = Combat.run_souls
	enemy.take_damage(40.0, "player")
	if Combat.run_souls != souls_before + 10:
		failures.append("souls did not increment on kill")
	if not enemy.is_queued_for_deletion():
		failures.append("enemy not freed after lethal damage")

	var hp_before: float = player.health
	player.take_damage(10.0, "enemy")
	if not (player.health < hp_before):
		failures.append("player health did not decrease")

	var minion = load("res://scenes/Minion.tscn").instantiate()
	add_child(minion)
	minion.setup(20.0, 5.0, 100.0)
	if not minion.is_in_group("minion"):
		failures.append("minion group missing")

	var bolt = load("res://scenes/Projectile.tscn").instantiate()
	bolt.owner_team = "player"
	bolt.position = Vector2(400, 400)
	add_child(bolt)
	if bolt.collision_mask != 2:
		failures.append("projectile mask wrong")

	_finish()

func _finish() -> void:
	if failures.is_empty():
		print("COMBAT_SMOKE_PASS")
		get_tree().quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("COMBAT_SMOKE_FAIL")
		get_tree().quit(1)
