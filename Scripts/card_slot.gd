class_name CardSlot
extends Node2D
## One Card Slot on the Board. Which Minion is in it lives in Battle, not here.

const HIGHLIGHT_COLOR: Color = Color(1, 0.85, 0.3)

@export var side: Battle.SideId = Battle.SideId.PLAYER
## Position in its side's row, 0 (left) to 4 (right).
@export_range(0, 4) var index: int = 0

@onready var image: Sprite2D = $CardSlotImage


## Marks this slot as a valid place to drop the dragged Card.
func set_highlighted(highlighted: bool) -> void:
	image.modulate = HIGHLIGHT_COLOR if highlighted else Color.WHITE
