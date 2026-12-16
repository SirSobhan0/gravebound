extends Node

# Central combat bookkeeping for the run: souls, kills, damage events.
signal enemy_died(souls: int)
signal player_damaged(amount: float)
signal player_died

var run_souls: int = 0
var run_kills: int = 0

func _ready() -> void:
	run_souls = 0
	run_kills = 0

func add_souls(amount: int) -> void:
	run_souls += amount
	run_kills += 1
	emit_signal("enemy_died", amount)

func damage_player(amount: float) -> void:
	emit_signal("player_damaged", amount)

func kill_player() -> void:
	emit_signal("player_died")
