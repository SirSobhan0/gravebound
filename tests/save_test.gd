extends Node

func _ready() -> void:
	var failures: Array[String] = []
	SaveManager.begin_test_save()
	SaveManager.essence = 500
	SaveManager.save_game()

	var before_hp: int = SaveManager.max_health_bonus
	if not SaveManager.apply_upgrade(0):
		failures.append("apply_upgrade(0) failed")
	if SaveManager.essence != 475:
		failures.append("essence after upgrade 0 = %d, expected 475" % SaveManager.essence)

	if not SaveManager.apply_upgrade(2):
		failures.append("apply_upgrade(2) failed")
	if SaveManager.essence != 400:
		failures.append("essence after upgrade 2 = %d, expected 400" % SaveManager.essence)

	SaveManager.max_health_bonus = 0
	SaveManager.spell_damage_bonus = 1.0
	SaveManager.essence = 0
	SaveManager.load_game()

	if SaveManager.max_health_bonus != before_hp + 1:
		failures.append("max_health_bonus did not persist (%d)" % SaveManager.max_health_bonus)
	if SaveManager.spell_damage_bonus <= 1.0:
		failures.append("spell_damage_bonus did not persist (%f)" % SaveManager.spell_damage_bonus)
	if SaveManager.essence != 400:
		failures.append("essence did not persist (%d)" % SaveManager.essence)
	if SaveManager.upgrade_level(0) != 1 or SaveManager.upgrade_level(2) != 1:
		failures.append("upgrade levels did not persist (%d,%d)" % [SaveManager.upgrade_level(0), SaveManager.upgrade_level(2)])

	if failures.is_empty():
		print("SAVE_SMOKE_PASS hp=%d spell=%.2f essence=%d" % [SaveManager.max_health_bonus, SaveManager.spell_damage_bonus, SaveManager.essence])
		get_tree().quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		print("SAVE_SMOKE_FAIL")
		get_tree().quit(1)
