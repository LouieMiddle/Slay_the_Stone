class_name CardData
extends Resource

@export var card_name: String = ""
@export var cost: int = 0
@export var image: Texture2D


## Each card type returns the scene (a CardBody) that displays it.
func get_body_scene() -> PackedScene:
	push_error("%s does not override get_body_scene()" % get_script().get_global_name())
	return null


## Whether playing this Card needs a target: a Card Slot for a Minion, an enemy Minion or Hero for a Damage Spell.
func needs_target() -> bool:
	return false
