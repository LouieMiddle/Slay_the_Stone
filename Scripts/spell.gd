class_name Spell
extends MarginContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func set_stats(attack: int, block: int):
	$VBoxContainer/RichTextLabel.text = "Deal %s damage and block for %s damage" % [
		str(attack),
		str(block),
	]
