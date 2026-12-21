class_name BattleSide
extends RefCounted
## One side's state in a Battle. Only Battle changes it; scenes read it through Battle's queries.

## Top of the Deck is the front of the array.
var deck: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []
var energy: int = 0
var hero_health: int = Battle.HERO_HEALTH
var hero_block: int = 0


func _init(deck_list: DeckList) -> void:
	# Copy, so the Battle never changes the shared DeckList resource
	deck = deck_list.cards.duplicate()
