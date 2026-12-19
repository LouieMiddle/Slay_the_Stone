class_name Minion
extends CardBody


func setup(data: CardData) -> void:
	var minion := data as MinionData
	$Sprite2D.texture = minion.image
	$AttackLabel.text = str(minion.attack)
	$HealthLabel.text = str(minion.health)
