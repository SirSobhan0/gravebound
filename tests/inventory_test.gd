extends Node

func _ready() -> void:
	SaveManager.begin_test_save()
	var enemies: int = RoomGenerator.enemy_names().size()
	var minions: int = RoomGenerator.minion_types().size()
	var upgrades := 0
	var upgrade_max := 0
	for i in range(8):
		if SaveManager.upgrade_name(i) != "Unknown":
			upgrades += 1
			upgrade_max += SaveManager.upgrade_max_level(i)
	var boss_count := 0
	for f in [1, 2, 3]:
		var data = RoomGenerator.generate_floor(f, 42)
		for r in data.get("rooms", []):
			if r.get("is_boss", false):
				boss_count += 1
	var spell_variants := 0
	for slot in ["bolt", "drain", "summon"]:
		spell_variants += RunState.spell_options(slot).size()
	var boons: int = RunState.BOONS.size()
	var bearers: int = RunState.BEARERS.size()
	var capped: int = 0
	for id in RunState.BOONS.keys():
		if int(RunState.BOONS[id].get("max", 1)) > 0:
			capped += 1
	var player_script = load("res://scripts/Player.gd")
	var has_spells: bool = player_script != null
	print("INVENTORY enemy_types=%d minion_types=%d meta_upgrades=%d upgrade_max_levels=%d bearers=%d bosses=%d floors=3 spell_slots=3 spell_variants=%d boons=%d capped_boons=%d spells_script=%s" % [enemies, minions, upgrades, upgrade_max, bearers, boss_count, spell_variants, boons, capped, str(has_spells)])
	get_tree().quit(0)
