class_name Minion
extends CardBody

var _battle: Battle
var _side: Battle.SideId
var _slot: int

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


## Keeps showing the live Attack and Health of the Minion in side's slot as Battle changes them.
func track(battle: Battle, side: Battle.SideId, slot: int) -> void:
	_battle = battle
	_side = side
	_slot = slot
	battle.damage_taken.connect(_on_damage_taken)
	show_state(battle.minion(side, slot))


func _on_damage_taken(target: BattleTarget, _amount: int, _blocked: int) -> void:
	if target.side != _side or target.slot_index != _slot:
		return
	var minion: MinionState = _battle.minion(_side, _slot)
	if minion != null:
		show_state(minion)
