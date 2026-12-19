class_name MinionData
extends CardData

@export var attack: int = 0
@export var health: int = 0


func get_body_scene() -> PackedScene:
	return load("res://Scenes/Minion.tscn")
