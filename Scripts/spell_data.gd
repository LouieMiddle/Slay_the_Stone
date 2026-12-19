class_name SpellData
extends CardData

@export var attack: int = 0
@export var block: int = 0


func get_body_scene() -> PackedScene:
	return load("res://Scenes/Spell.tscn")
