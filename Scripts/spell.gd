class_name Spell
extends CardBody


func setup(data: CardData) -> void:
	var spell := data as SpellData
	$Sprite2D.texture = spell.image
	$DescriptionLabel.text = describe(spell)


static func describe(spell: SpellData) -> String:
	var effects: PackedStringArray = []
	if spell.damage > 0:
		effects.append("Deal %d damage" % spell.damage)
	if spell.block > 0:
		effects.append("Gain %d block" % spell.block)
	return ". ".join(effects) + "." if not effects.is_empty() else ""
