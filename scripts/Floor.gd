class_name Floor
extends Node2D

const ROOM_W := 480.0
const ROOM_H := 360.0

@onready var hud = $UILayer/HUD
@onready var pause_menu = $UILayer/PauseMenu

var floor_index: int = 1
var floor_data: Dictionary = {}
var room_nodes: Dictionary = {}
var visited: Dictionary = {}
var current_index: int = 0
var player = null
var changing: bool = false
var overlay = null
var spawned_party: Dictionary = {}

func _ready() -> void:
	floor_index = RoomGenerator.next_floor_index
	if not RoomGenerator.next_floor_data.is_empty():
		floor_data = RoomGenerator.next_floor_data.duplicate(true)
	else:
		floor_data = RoomGenerator.generate_floor(floor_index, randi())
	RoomGenerator.next_floor_data = {}
	RunState.omen = str(floor_data.get("omen", "none"))
	RunState.revives_left = RunState.boon_stacks("undying")
	UIManager.clear_boss()
	UIManager.set_floor(floor_index)
	UIManager.souls = 0
	player = load("res://scenes/Player.tscn").instantiate()
	add_child(player)
	player.died.connect(_on_player_died)
	_spawn_party()
	current_index = int(floor_data.get("start", 0))
	_enter_room(current_index, "", true)
	if hud:
		if hud.has_signal("pause_pressed"):
			hud.pause_pressed.connect(_on_pause_pressed)
		if hud.has_method("update_minimap"):
			hud.update_minimap(floor_data, visited, current_index)
	if pause_menu:
		pause_menu.restart_requested.connect(_on_pause_restart)
		pause_menu.abandon_requested.connect(_on_pause_abandon)
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()

func _spawn_party() -> void:
	for member in RunState.alive_party():
		_spawn_party_member(member)
	if not RunState.party_changed.is_connected(_on_party_changed):
		RunState.party_changed.connect(_on_party_changed)

func _spawn_party_member(member: Dictionary) -> void:
	var idx: int = int(member.get("index", 0))
	if spawned_party.has(idx):
		return
	spawned_party[idx] = true
	var ally = load("res://scenes/Minion.tscn").instantiate()
	ally.configure_party(member)
	ally.follow_target = player
	add_child(ally)
	ally.position = player.position + Vector2(randf_range(-52.0, 52.0), randf_range(30.0, 64.0))

func _on_party_changed() -> void:
	if player == null or not is_instance_valid(player):
		return
	for member in RunState.alive_party():
		if not spawned_party.has(int(member.get("index", 0))):
			_spawn_party_member(member)

func _room_data(index: int) -> Dictionary:
	var rooms: Array = floor_data.get("rooms", [])
	if index >= 0 and index < rooms.size():
		return rooms[index]
	return {}

func _enter_room(index: int, move_dir: String, first: bool = false) -> void:
	if not room_nodes.has(index):
		var room = load("res://scenes/Room.tscn").instantiate()
		room.position = Vector2.ZERO
		add_child(room)
		room.setup(_room_data(index), floor_index)
		room.exit_entered.connect(_on_room_exit.bind(room))
		room_nodes[index] = room
	for i in room_nodes.keys():
		var r = room_nodes[i]
		var active: bool = int(i) == index
		r.visible = active
		r.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
		if active and not first:
			r.on_enter(move_dir)
	current_index = index
	visited[index] = true
	if first:
		player.global_position = Vector2(110.0, ROOM_H / 2.0)
	else:
		player.global_position = _entry_position(move_dir)
		player.facing = _move_vector(move_dir)
		if player.camera:
			player.camera.reset_smoothing()
	_fit_camera()
	_gather_followers()
	_update_hud()
	if hud and hud.has_method("show_floor_banner"):
		hud.show_floor_banner(floor_index, RoomGenerator.act_name(floor_index))

func _gather_followers() -> void:
	# Companions and the risen dead walk in with you.
	for m in get_tree().get_nodes_in_group("minion"):
		if m == null or not is_instance_valid(m):
			continue
		m.global_position = player.global_position + Vector2(randf_range(-44.0, 44.0), randf_range(24.0, 56.0))

func _move_vector(move_dir: String) -> Vector2:
	if move_dir == "e":
		return Vector2.RIGHT
	if move_dir == "w":
		return Vector2.LEFT
	if move_dir == "n":
		return Vector2.UP
	if move_dir == "s":
		return Vector2.DOWN
	return Vector2.RIGHT

func _entry_position(move_dir: String) -> Vector2:
	if move_dir == "e":
		return Vector2(80.0, ROOM_H / 2.0)
	if move_dir == "w":
		return Vector2(ROOM_W - 80.0, ROOM_H / 2.0)
	if move_dir == "s":
		return Vector2(ROOM_W / 2.0, 80.0)
	if move_dir == "n":
		return Vector2(ROOM_W / 2.0, ROOM_H - 80.0)
	return Vector2(110.0, ROOM_H / 2.0)

func _update_hud() -> void:
	var rooms: Array = floor_data.get("rooms", [])
	UIManager.room_index = visited.size()
	UIManager.room_total = rooms.size()
	if hud and hud.has_method("update_minimap"):
		hud.update_minimap(floor_data, visited, current_index)

func _fit_camera() -> void:
	if player == null or player.camera == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var zoom: float = maxf(vp.x / ROOM_W, vp.y / ROOM_H)
	player.camera.zoom = Vector2(zoom, zoom)
	player.camera.limit_left = 0
	player.camera.limit_top = 0
	player.camera.limit_right = int(ROOM_W)
	player.camera.limit_bottom = int(ROOM_H)

func _process(_delta: float) -> void:
	_maybe_offer_rewards()

func _maybe_offer_rewards() -> void:
	if changing or overlay != null or get_tree().paused:
		return
	if player == null or not is_instance_valid(player):
		return
	if RunState.pending_skill_picks > 0:
		_open_skill_draft()
	elif RunState.pending_boon_picks > 0:
		_open_boon_draft()

func _open_skill_draft() -> void:
	var choices: Array = RunState.roll_skill_choices(3)
	if choices.is_empty():
		RunState.pending_skill_picks = 0
		return
	get_tree().paused = true
	overlay = load("res://scenes/SpellSelect.tscn").instantiate()
	overlay.overlay_mode = true
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	$UILayer.add_child(overlay)
	if overlay.has_signal("done"):
		overlay.done.connect(_on_overlay_done)

func _open_boon_draft() -> void:
	if RunState.available_ids().is_empty():
		RunState.pending_boon_picks = 0
		return
	get_tree().paused = true
	overlay = load("res://scenes/BoonSelect.tscn").instantiate()
	overlay.overlay_mode = true
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	$UILayer.add_child(overlay)
	if overlay.has_signal("done"):
		overlay.done.connect(_on_overlay_done)

func _on_overlay_done() -> void:
	get_tree().paused = false
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null
	if hud and hud.has_method("refresh_skills"):
		hud.refresh_skills()

func _on_room_exit(dir_name: String, room) -> void:
	if changing:
		return
	if room != room_nodes.get(current_index):
		return
	if not room.is_cleared():
		if hud and hud.has_method("show_flash"):
			hud.show_flash("Clear the room first.")
		return
	if dir_name == "boss":
		_advance_floor()
		return
	var data: Dictionary = _room_data(current_index)
	var nb: Dictionary = data.get("neighbors", {})
	if not nb.has(dir_name) or int(nb[dir_name]) < 0:
		return
	_enter_room(int(nb[dir_name]), dir_name)

func _advance_floor() -> void:
	if changing:
		return
	get_tree().paused = false
	changing = true
	if floor_index >= RoomGenerator.FLOOR_COUNT:
		SaveManager.record_floor_beaten()
		_bank_souls()
		SaveManager.complete_cycle()
		get_tree().change_scene_to_file("res://scenes/Win.tscn")
		return
	SaveManager.record_floor_beaten()
	_bank_souls()
	RunState.boons_to_pick = 0
	RoomGenerator.next_floor_index = floor_index + 1
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(floor_index + 1, int(floor_data.get("seed", 0)) + 17)
	get_tree().change_scene_to_file("res://scenes/BoonSelect.tscn")

func _bank_souls() -> int:
	var amount: int = int(round(float(Combat.run_souls) * RunState.essence_mult))
	SaveManager.add_essence(amount)
	return amount

func _bank_and_remember() -> void:
	_bank_souls()
	SaveManager.remember_ring_floor(floor_index)
	SaveManager.remember_echo(RunState.last_skill())

func _on_player_died() -> void:
	if changing:
		return
	get_tree().paused = false
	changing = true
	SaveManager.record_death()
	_bank_and_remember()
	get_tree().change_scene_to_file("res://scenes/Lose.tscn")

func _on_pause_pressed() -> void:
	if pause_menu:
		pause_menu.open_menu()

func _on_pause_restart() -> void:
	get_tree().paused = false
	changing = true
	RoomGenerator.next_floor_index = floor_index
	RoomGenerator.next_floor_data = RoomGenerator.generate_floor(floor_index, randi())
	get_tree().change_scene_to_file("res://scenes/Floor.tscn")

func _on_pause_abandon() -> void:
	get_tree().paused = false
	changing = true
	_bank_and_remember()
	get_tree().change_scene_to_file("res://scenes/Hub.tscn")
