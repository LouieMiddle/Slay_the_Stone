class_name Minion
extends CardBody

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_label: RichTextLabel = $AttackLabel
@onready var health_label: RichTextLabel = $HealthLabel


func setup(data: CardData) -> void:
	var minion := data as MinionData
	sprite.texture = minion.image
	attack_label.text = str(minion.attack)
	health_label.text = str(minion.health)


## Shows a Minion on the Board's current Attack and Health instead of the printed ones.
func show_state(minion: MinionState) -> void:
	attack_label.text = str(minion.attack)
	health_label.text = str(minion.health)
