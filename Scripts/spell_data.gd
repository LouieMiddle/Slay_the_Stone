class_name SpellData
extends CardData

@export var attack: int = 0
@export var block: int = 0

const body_view_scene: PackedScene = preload("res://Scenes/Spell.tscn")


func setup_body(body_container: Node) -> void:
	var view: Node = body_view_scene.instantiate()
	body_container.add_child(view)
	view.set_stats(attack, block)
