class_name MinionState
extends RefCounted
## A Minion on the Board. Its runtime Attack and Health live here, so the shared Card resource is never changed.

var card: MinionData
var attack: int
var health: int
## Ready to attack: set at the start of its owner's Turn, cleared once it attacks.
var can_attack: bool = false


func _init(minion_card: MinionData) -> void:
	card = minion_card
	attack = minion_card.attack
	health = minion_card.health
