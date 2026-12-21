class_name Deck
extends Node2D
## Shows how many Cards are left in a Deck. Battle does the drawing; this only displays the count.

@onready var sprite: Sprite2D = $Sprite2D
@onready var count_label: RichTextLabel = $RichTextLabel


func _ready() -> void:
	# So cards appear to come from the top of the deck
	sprite.z_index = -2
	count_label.z_index = -1


func set_count(count: int) -> void:
	count_label.text = str(count)
