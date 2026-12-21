class_name Battle
extends RefCounted
## All Battle state and rules, with no scene (ADR 0003). Scenes call its commands and react to its signals.

const HAND_SIZE: int = 5
const ENERGY_PER_TURN: int = 3
const HERO_HEALTH: int = 30
## Card Slots in each side's Board row.
const BOARD_SIZE: int = 5

signal turn_started(side: SideId)
signal turn_ended(side: SideId)
signal card_drawn(side: SideId, card: CardData)
## The Card at the front of the side's Hand went to its Discard Pile.
signal card_discarded(side: SideId, card: CardData)
## The Card at hand_index of the side's Hand was played at target (null for none) and has resolved:
## a Spell is in the Discard Pile, a Minion on the Board.
signal card_played(side: SideId, hand_index: int, card: CardData, target: BattleTarget)
## The side's Discard Pile was shuffled into a new Deck.
signal deck_reshuffled(side: SideId)
signal energy_changed(side: SideId, energy: int)
## blocked is how much of amount the Hero's Block absorbed.
signal damage_taken(target: BattleTarget, amount: int, blocked: int)
signal block_changed(side: SideId, block: int)
signal minion_placed(side: SideId, slot: int, minion: MinionState)
signal minion_attacked(side: SideId, slot: int, target: BattleTarget)
## The Minion left the Board at 0 Health or less; its Card is now in its owner's Discard Pile.
signal minion_defeated(side: SideId, slot: int, card: MinionData)
## A Hero reached 0 Health or less. Every command is rejected from now on.
signal battle_ended(winner: SideId)

enum SideId { PLAYER, ENEMY }

var _sides: Array[BattleSide] = []
var _active_side: SideId = SideId.PLAYER
var _rng: RandomNumberGenerator
var _started: bool = false
var _over: bool = false
var _winner: SideId = SideId.PLAYER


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
	if not _started or _over:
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


## Plays the Card at hand_index of the active side's Hand at target (null for no target).
func play_card(hand_index: int, target: BattleTarget = null) -> bool:
	if not can_play(hand_index):
		return false
	var side: SideId = _active_side
	var battle_side: BattleSide = _sides[side]
	var card: CardData = battle_side.hand[hand_index]
	if not _is_legal_target(hand_index, target):
		return false
	battle_side.hand.remove_at(hand_index)
	battle_side.energy -= card.cost
	energy_changed.emit(side, battle_side.energy)
	if card is MinionData:
		var minion := MinionState.new(card)
		battle_side.board[target.slot_index] = minion
		minion_placed.emit(side, target.slot_index, minion)
	else:
		var spell := card as SpellData
		if spell.damage > 0:
			_deal_damage(target, spell.damage)
		if spell.block > 0:
			_gain_block(side, spell.block)
		battle_side.discard_pile.append(card)
	card_played.emit(side, hand_index, card, target)
	return true


## The active side's Minion in slot attacks target once this Turn, dealing its Attack. Only the attacker deals damage.
func attack(side: SideId, slot: int, target: BattleTarget) -> bool:
	if not can_attack(side, slot):
		return false
	if not attack_targets(side, slot).any(func(valid: BattleTarget) -> bool: return valid.equals(target)):
		return false
	var minion: MinionState = _sides[side].board[slot]
	minion.can_attack = false
	minion_attacked.emit(side, slot, target)
	_deal_damage(target, minion.attack)
	return true


## DEBUG, for playtesting Attacks while the Enemy is passive (removed in ticket 07): puts a Minion straight
## into an empty Card Slot, with no Card, Cost or Turn involved.
func debug_place_minion(side: SideId, slot: int, card: MinionData) -> bool:
	if _sides[side].board[slot] != null:
		return false
	var minion := MinionState.new(card)
	_sides[side].board[slot] = minion
	minion_placed.emit(side, slot, minion)
	return true


## Whose Turn it is.
func active_side() -> SideId:
	return _active_side


## Whether the active side can play the Card at hand_index of its Hand.
func can_play(hand_index: int) -> bool:
	var battle_side: BattleSide = _sides[_active_side]
	if not _started or _over or hand_index < 0 or hand_index >= battle_side.hand.size():
		return false
	var card: CardData = battle_side.hand[hand_index]
	if card.cost > battle_side.energy:
		return false
	if card.needs_target():
		return not valid_targets(hand_index).is_empty()
	return true


## Whether the Minion in side's slot can attack now: it's that side's Turn and the Minion is ready.
func can_attack(side: SideId, slot: int) -> bool:
	if not _started or _over or side != _active_side or slot < 0 or slot >= BOARD_SIZE:
		return false
	var minion: MinionState = _sides[side].board[slot]
	return minion != null and minion.can_attack


## What the Minion in side's slot can attack: the enemy Hero and enemy Minions.
func attack_targets(side: SideId, slot: int) -> Array[BattleTarget]:
	var targets: Array[BattleTarget] = []
	if can_attack(side, slot):
		targets.append(BattleTarget.hero(_other(side)))
		targets.append_array(_enemy_minion_targets(side))
	return targets


## What the Card at hand_index of the active side's Hand can be aimed at. Empty for a Card with no target.
func valid_targets(hand_index: int) -> Array[BattleTarget]:
	var targets: Array[BattleTarget] = []
	var card: CardData = _sides[_active_side].hand[hand_index]
	if card is MinionData:
		var board: Array[MinionState] = _sides[_active_side].board
		for slot in BOARD_SIZE:
			if board[slot] == null:
				targets.append(BattleTarget.slot(_active_side, slot))
	elif card.needs_target():
		targets.append(BattleTarget.hero(_other(_active_side)))
		targets.append_array(_enemy_minion_targets(_active_side))
	return targets


func is_over() -> bool:
	return _over


## The side that won. Only meaningful once is_over().
func winner() -> SideId:
	return _winner


## The Minion in a side's Card Slot, or null if it's empty.
func minion(side: SideId, slot: int) -> MinionState:
	return _sides[side].board[slot]


func hand(side: SideId) -> Array[CardData]:
	return _sides[side].hand.duplicate()


func deck_count(side: SideId) -> int:
	return _sides[side].deck.size()


func discard_count(side: SideId) -> int:
	return _sides[side].discard_pile.size()


func energy(side: SideId) -> int:
	return _sides[side].energy


func hero_health(side: SideId) -> int:
	return _sides[side].hero_health


func hero_block(side: SideId) -> int:
	return _sides[side].hero_block


func _start_turn(side: SideId) -> void:
	_active_side = side
	turn_started.emit(side)
	var battle_side: BattleSide = _sides[side]
	if battle_side.hero_block > 0:
		battle_side.hero_block = 0
		block_changed.emit(side, 0)
	battle_side.energy = ENERGY_PER_TURN
	energy_changed.emit(side, battle_side.energy)
	for i in HAND_SIZE:
		_draw(side)
	for minion: MinionState in battle_side.board:
		if minion != null:
			minion.can_attack = true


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


func _is_legal_target(hand_index: int, target: BattleTarget) -> bool:
	var card: CardData = _sides[_active_side].hand[hand_index]
	if not card.needs_target():
		return target == null
	return valid_targets(hand_index).any(func(valid: BattleTarget) -> bool: return valid.equals(target))


## Occupied Card Slots on the other side's row.
func _enemy_minion_targets(side: SideId) -> Array[BattleTarget]:
	var targets: Array[BattleTarget] = []
	var enemy_side: SideId = _other(side)
	for slot in BOARD_SIZE:
		if _sides[enemy_side].board[slot] != null:
			targets.append(BattleTarget.slot(enemy_side, slot))
	return targets


func _deal_damage(target: BattleTarget, amount: int) -> void:
	if not target.is_hero():
		_damage_minion(target, amount)
		return
	var battle_side: BattleSide = _sides[target.side]
	var blocked: int = mini(battle_side.hero_block, amount)
	battle_side.hero_block -= blocked
	battle_side.hero_health -= amount - blocked
	if blocked > 0:
		block_changed.emit(target.side, battle_side.hero_block)
	damage_taken.emit(target, amount, blocked)
	if battle_side.hero_health <= 0 and not _over:
		_over = true
		_winner = _other(target.side)
		battle_ended.emit(_winner)


func _damage_minion(target: BattleTarget, amount: int) -> void:
	var minion: MinionState = _sides[target.side].board[target.slot_index]
	minion.health -= amount
	damage_taken.emit(target, amount, 0)
	# Excess damage is lost: it never carries over to the Hero
	if minion.health <= 0:
		var battle_side: BattleSide = _sides[target.side]
		battle_side.board[target.slot_index] = null
		battle_side.discard_pile.append(minion.card)
		minion_defeated.emit(target.side, target.slot_index, minion.card)


func _gain_block(side: SideId, amount: int) -> void:
	var battle_side: BattleSide = _sides[side]
	battle_side.hero_block += amount
	block_changed.emit(side, battle_side.hero_block)


## Fisher-Yates with the Battle's own RNG, so a seed always gives the same order.
func _shuffle(cards: Array[CardData]) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var swap: CardData = cards[i]
		cards[i] = cards[j]
		cards[j] = swap


func _other(side: SideId) -> SideId:
	return SideId.ENEMY if side == SideId.PLAYER else SideId.PLAYER
