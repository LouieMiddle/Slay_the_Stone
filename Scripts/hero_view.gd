class_name HeroView
extends Node2D
## Shows one side's Hero (placeholder portrait, Health and Block), kept up to date from Battle's signals.

@export var side: Battle.SideId = Battle.SideId.PLAYER

var _battle: Battle

@onready var highlight: ColorRect = $Highlight
@onready var health_label: Label = $HealthLabel
@onready var block_label: Label = $BlockLabel


func bind(battle: Battle) -> void:
	_battle = battle
	battle.damage_taken.connect(_on_damage_taken)
	battle.block_changed.connect(_on_block_changed)
	_update()


## Marks this Hero as a valid target while a Card is dragged.
func set_highlighted(highlighted: bool) -> void:
	highlight.visible = highlighted


func _on_damage_taken(target: BattleTarget, _amount: int, _blocked: int) -> void:
	if target.side == side and target.is_hero():
		_update()


func _on_block_changed(changed_side: Battle.SideId, _block: int) -> void:
	if changed_side == side:
		_update()


func _update() -> void:
	health_label.text = "Health: %d" % _battle.hero_health(side)
	block_label.text = "Block: %d" % _battle.hero_block(side)
