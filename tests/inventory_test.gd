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
	for f in [1, 2, 3, 4, 5]:
		var data = RoomGenerator.generate_floor(f, 42)
		for r in data.get("rooms", []):
			if r.get("is_boss", false):
				boss_count += 1
	var skills := RunState.SKILLS.size()
	var schools := {}
	for id in RunState.SKILLS.keys():
		var s: String = str(RunState.SKILLS[id].get("school", ""))
		schools[s] = int(schools.get(s, 0)) + 1
	var boons: int = RunState.BOONS.size()
	var bearers: int = RunState.BEARERS.size()
	var capped: int = 0
	for id in RunState.BOONS.keys():
		if int(RunState.BOONS[id].get("max", 1)) > 0:
			capped += 1
	var player_script = load("res://scripts/Player.gd")
	var has_skills: bool = player_script != null
	var party_pool: int = RunState.COMPANION_POOL.size()
	var boss_styles := {}
	for f in [1, 2, 3, 4, 5]:
		boss_styles[RoomGenerator.boss_kind(f)] = true
	print("INVENTORY enemy_types=%d minion_types=%d meta_upgrades=%d upgrade_max_levels=%d bearers=%d bosses=%d boss_styles=%d floors=%d omens=%d skills=%d schools=%d max_skill_slots=%d party_pool=%d boons=%d capped_boons=%d ring_max_level=%d skills_script=%s" % [enemies, minions, upgrades, upgrade_max, bearers, boss_count, boss_styles.size(), RoomGenerator.FLOOR_COUNT, RoomGenerator.OMENS.size() - 1, skills, schools.size(), RunState.MAX_SKILL_SLOTS, party_pool, boons, capped, RunState.RING_MAX_LEVEL, str(has_skills)])
	get_tree().quit(0)
