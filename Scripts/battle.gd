class_name Battle
extends RefCounted
## All Battle state and rules, with no scene (ADR 0003). Scenes call its commands and react to its signals.

const HAND_SIZE: int = 5
const ENERGY_PER_TURN: int = 3

signal turn_started(side: SideId)
signal turn_ended(side: SideId)
signal card_drawn(side: SideId, card: CardData)
## The Card at the front of the side's Hand went to its Discard Pile.
signal card_discarded(side: SideId, card: CardData)
## The side's Discard Pile was shuffled into a new Deck.
signal deck_reshuffled(side: SideId)
signal energy_changed(side: SideId, energy: int)

enum SideId { PLAYER, ENEMY }

var _sides: Array[BattleSide] = []
var _active_side: SideId = SideId.PLAYER
var _rng: RandomNumberGenerator
var _started: bool = false


func _init(player_deck: DeckList, enemy_deck: DeckList, rng: RandomNumberGenerator) -> void:
	_sides = [BattleSide.new(player_deck), BattleSide.new(enemy_deck)]
	_rng = rng


## Shuffles both Decks and starts the player's Turn.
func start() -> bool:
	if _started:
		return false
	_started = true
	for battle_side: BattleSide in _sides:
		_shuffle(battle_side.deck)
	_start_turn(SideId.PLAYER)
	return true


## Ends the active side's Turn and starts the other side's.
func end_turn() -> bool:
	if not _started:
		return false
	var side: SideId = _active_side
	var battle_side: BattleSide = _sides[side]
	while not battle_side.hand.is_empty():
		var card: CardData = battle_side.hand.pop_front()
		battle_side.discard_pile.append(card)
		card_discarded.emit(side, card)
	battle_side.energy = 0
	energy_changed.emit(side, battle_side.energy)
	turn_ended.emit(side)
	_start_turn(_other(side))
	return true


## Whose Turn it is.
func active_side() -> SideId:
	return _active_side


func hand(side: SideId) -> Array[CardData]:
	return _sides[side].hand.duplicate()


func deck_count(side: SideId) -> int:
	return _sides[side].deck.size()


func discard_count(side: SideId) -> int:
	return _sides[side].discard_pile.size()


func energy(side: SideId) -> int:
	return _sides[side].energy


func _start_turn(side: SideId) -> void:
	_active_side = side
	turn_started.emit(side)
	var battle_side: BattleSide = _sides[side]
	battle_side.energy = ENERGY_PER_TURN
	energy_changed.emit(side, battle_side.energy)
	for i in HAND_SIZE:
		_draw(side)


func _draw(side: SideId) -> void:
	var battle_side: BattleSide = _sides[side]
	if battle_side.deck.is_empty() and battle_side.discard_pile.is_empty():
		return
	if battle_side.deck.is_empty():
		battle_side.deck = battle_side.discard_pile
		battle_side.discard_pile = []
		_shuffle(battle_side.deck)
		deck_reshuffled.emit(side)
	var card: CardData = battle_side.deck.pop_front()
	battle_side.hand.append(card)
	card_drawn.emit(side, card)


## Fisher-Yates with the Battle's own RNG, so a seed always gives the same order.
func _shuffle(cards: Array[CardData]) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var swap: CardData = cards[i]
		cards[i] = cards[j]
		cards[j] = swap


func _other(side: SideId) -> SideId:
	return SideId.ENEMY if side == SideId.PLAYER else SideId.PLAYER
