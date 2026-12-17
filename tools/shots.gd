extends Node

# Renders key screens at 1280x720 and saves PNGs into docs/screenshots.
# Run (needs a real display, not --headless):
#   godot --path . --resolution 1280x720 res://tools/Shots.tscn

const OUT_DIR := "res://docs/screenshots"

func _ready() -> void:
	get_window().size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	SaveManager.begin_test_save()
	# Showcase a mid-progress profile for the hub captures.
	SaveManager.essence = 140
	SaveManager.floors_beaten = 4
	SaveManager.run_deaths = 2
	SaveManager.ring_floor = 2
	SaveManager.upgrade_levels = [2, 1, 0, 0, 1, 0, 1, 0]
	SaveManager.max_health_bonus = 2
	SaveManager.attack_bonus = 1
	SaveManager.soul_gain_bonus = 1.25
	SaveManager.movement_bonus = 0.15
	SaveManager.save_game()
	await _frames(3)

	# 1. Title / hub
	var hub = load("res://scenes/Hub.tscn").instantiate()
	add_child(hub)
	await _frames(6)
	await _capture("hub.png")
	hub._on_upgrades_pressed()
	await _frames(6)
	await _capture("upgrade_menu.png")
	if hub.menu and is_instance_valid(hub.menu):
		hub.menu.queue_free()
	await _frames(2)
	remove_child(hub)
	hub.queue_free()
	await _frames(2)

	# 2. Bearer reveal (random mortal chosen by the Ring)
	RunState.reset()
	var bearer = load("res://scenes/BearerSelect.tscn").instantiate()
	add_child(bearer)
	await _frames(6)
	await _capture("bearer_select.png")
	remove_child(bearer)
	bearer.queue_free()
	await _frames(2)

	# 3. Skill draft (ring level up)
	RunState.set_bearer("lich")
	RunState.reset()
	RunState.learn_skill("scattershot")
	RunState.pending_skill_picks = 1
	var spells = load("res://scenes/SpellSelect.tscn").instantiate()
	spells.overlay_mode = false
	add_child(spells)
	await _frames(6)
	await _capture("spell_select.png")
	remove_child(spells)
	spells.queue_free()
	await _frames(2)

	# 4. Boon select (with a stack already taken)
	RunState.reset()
	RunState.add_boon("bone_splinter")
	RunState.add_boon("keen_eye")
	Combat.run_souls = 40
	var boons = load("res://scenes/BoonSelect.tscn").instantiate()
	add_child(boons)
	await _frames(6)
	await _capture("boon_select.png")
	remove_child(boons)
	boons.queue_free()
	await _frames(2)

	# 5. Gameplay: start room, combat room, pause menu
	RunState.set_bearer("knight")
	RunState.reset()
	RunState.add_boon("twin_bolt")
	RunState.add_boon("bone_splinter")
	RunState.learn_skill("bone_lance")
	RunState.learn_skill("shade_burst")
	RunState.learn_skill("bone_host")
	RunState.build_party(2)
	Combat.run_souls = 25
	Combat.run_kills = 3
	RoomGenerator.next_floor_index = 2
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(2, 20261216)
	var floor_node = load("res://scenes/Floor.tscn").instantiate()
	add_child(floor_node)
	await _frames(20)
	await _capture("game_start.png")
	var rooms: Array = floor_node.floor_data.get("rooms", [])
	var start: int = int(floor_node.floor_data.get("start", 0))
	var nb: Dictionary = rooms[start].get("neighbors", {})
	for d in ["e", "s", "w", "n"]:
		var ni: int = int(nb.get(d, -1))
		if ni >= 0 and str(rooms[ni].get("type", "")) == "combat":
			floor_node._enter_room(ni, d)
			break
	await _frames(30)
	await _capture("game_combat.png")
	floor_node.pause_menu.open_menu()
	await _frames(8)
	await _capture("pause_menu.png")
	if floor_node.pause_menu:
		floor_node.pause_menu.resume()
	await _frames(2)
	remove_child(floor_node)
	floor_node.queue_free()

	print("SHOTS_DONE")
	get_tree().quit(0)

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = ProjectSettings.globalize_path(OUT_DIR + "/" + file_name)
	img.save_png(path)
	print("shot ", path, " ", img.get_width(), "x", img.get_height())
