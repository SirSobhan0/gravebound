extends Node

# UI state autoload: holds current run values read by UI scenes.
var health: float = 100.0
var max_health: float = 100.0
var souls: int = 0
var floor_index: int = 1
var essence: int = 0
var run_over: bool = false
var won: bool = false

func _ready() -> void:
	_sync()

func _sync() -> void:
	essence = SaveManager.essence

func set_health(current: float, maximum: float) -> void:
	health = current
	max_health = maximum

func add_souls(amount: int) -> void:
	souls += amount

func set_floor(index: int) -> void:
	floor_index = index

var boss_name: String = ""
var boss_health: float = 0.0
var boss_max: float = 0.0

func set_boss(boss_name_value: String, hp: float, max_hp: float) -> void:
	boss_name = boss_name_value
	boss_health = hp
	boss_max = max_hp

func clear_boss() -> void:
	boss_name = ""
	boss_health = 0.0
	boss_max = 0.0

var room_index: int = 1
var room_total: int = 1
