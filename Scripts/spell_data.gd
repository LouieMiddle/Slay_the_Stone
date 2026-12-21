class_name SpellData
extends CardData

@export var damage: int = 0
@export var block: int = 0


func get_body_scene() -> PackedScene:
	return load("res://Scenes/Spell.tscn")


func needs_target() -> bool:
	return damage > 0
