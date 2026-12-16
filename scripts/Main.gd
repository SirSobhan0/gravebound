extends Node2D

func _ready() -> void:
	var hub_scene = load("res://scenes/Hub.tscn")
	if hub_scene:
		add_child(hub_scene.instantiate())
