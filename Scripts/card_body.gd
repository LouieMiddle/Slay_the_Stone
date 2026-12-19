@abstract
class_name CardBody
extends MarginContainer
## Base class for the type-specific part of a card (Spell, Minion, ...).
## Each subclass scene must have an AnimationPlayer with a "card_flip" animation.

@onready var animation_player: AnimationPlayer = $AnimationPlayer


## Fill in this view from the card's data. Called after the body is in the tree.
@abstract func setup(data: CardData) -> void


func card_flip() -> void:
	animation_player.play("card_flip")
