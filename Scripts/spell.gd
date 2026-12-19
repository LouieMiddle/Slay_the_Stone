class_name Spell
extends CardBody


func setup(data: CardData) -> void:
	var spell := data as SpellData
	$Sprite2D.texture = spell.image
	$DescriptionLabel.text = "Deal %d damage and block for %d damage" % [spell.attack, spell.block]
