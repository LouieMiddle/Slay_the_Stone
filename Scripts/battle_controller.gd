class_name BattleController
extends Node2D
## Owns the Battle, turns input into its commands and updates the views from its signals (ADR 0003).

## Pause on the Enemy's Turn so the player can see it happen.
const ENEMY_TURN_DELAY: float = 0.6
## A Card dropped above this line is on the Board (a Block Spell played there needs no target).
const BOARD_BOTTOM_Y: float = 390.0
## Minions on the Board are shown smaller than Cards in the Hand.
const BOARD_SCALE: float = 0.55
const UNPLAYABLE_TINT: Color = Color(0.5, 0.5, 0.5)
## Board Minions that can attack glow; ones that can't (just placed, or already attacked) are dimmed.
const READY_TINT: Color = Color(1.25, 1.2, 0.8)
const NOT_READY_TINT: Color = Color(0.55, 0.55, 0.55)
const DAMAGE_COLOR: Color = Color(1, 0.25, 0.2)
const card_scene: PackedScene = preload("res://Scenes/Card.tscn")

@export var player_deck_list: DeckList = preload("res://Cards/player_starting_deck.tres")
@export var enemy_deck_list: DeckList = preload("res://Cards/enemy_starting_deck.tres")
## DEBUG (removed in ticket 07): Knights put straight onto the Enemy's row at the start, for playtesting Attacks.
@export_range(0, 5) var debug_enemy_minions: int = 0

var battle: Battle
## The player's Hand Card views, in the same order as the Battle's Hand.
var hand_views: Array[Card] = []
## Card Slot views by side, then by slot index.
var slot_views: Array[Array] = [[], []]
## The Card views of Minions on the Board, by side then slot index (null when empty).
var board_views: Array[Array] = [[], []]

@onready var card_manager: CardManager = $CardManager
@onready var player_hand: PlayerHand = $PlayerHand
@onready var deck: Deck = $Deck
@onready var discard_pile_label: Label = $DiscardPileLabel
@onready var energy_label: Label = $EnergyLabel
@onready var turn_banner: Label = $TurnBanner
@onready var end_turn_button: Button = $EndTurnButton
@onready var hero_views: Array[HeroView] = [$PlayerHero, $EnemyHero]
@onready var input_manager: InputManager = $InputManager
@onready var end_screen: BattleEndScreen = $EndScreenLayer/BattleEndScreen


func _ready() -> void:
	for side: int in [Battle.SideId.PLAYER, Battle.SideId.ENEMY]:
		slot_views[side].resize(Battle.BOARD_SIZE)
		board_views[side].resize(Battle.BOARD_SIZE)
	for card_slot: CardSlot in find_children("*", "CardSlot", false):
		slot_views[card_slot.side][card_slot.index] = card_slot
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	battle = Battle.new(player_deck_list, enemy_deck_list, rng)
	battle.turn_started.connect(_on_turn_started)
	battle.card_drawn.connect(_on_card_drawn)
	battle.card_discarded.connect(_on_card_discarded)
	battle.deck_reshuffled.connect(_on_deck_reshuffled)
	battle.energy_changed.connect(_on_energy_changed)
	battle.card_played.connect(_on_card_played)
	battle.battle_ended.connect(_on_battle_ended)
	battle.minion_placed.connect(_on_minion_placed)
	battle.minion_attacked.connect(_on_minion_attacked)
	battle.minion_defeated.connect(_on_minion_defeated)
	battle.damage_taken.connect(_on_damage_taken)
	for hero_view: HeroView in hero_views:
		hero_view.bind(battle)
	card_manager.drag_started.connect(_on_drag_started)
	card_manager.card_dropped.connect(_on_card_dropped)
	card_manager.attack_started.connect(_on_attack_started)
	card_manager.attack_dropped.connect(_on_attack_dropped)
	end_turn_button.pressed.connect(_on_end_turn_button_pressed)
	end_screen.play_again_pressed.connect(_on_play_again_pressed)
	_update_counts()
	battle.start()
	for slot in debug_enemy_minions:
		battle.debug_place_minion(Battle.SideId.ENEMY, slot, load("res://Cards/knight.tres"))


func _on_end_turn_button_pressed() -> void:
	battle.end_turn()


## Stops all Battle input and shows the result over the Battle.
func _on_battle_ended(winner: Battle.SideId) -> void:
	input_manager.set_process_input(false)
	end_turn_button.disabled = true
	_clear_highlights()
	end_screen.show_result(winner == Battle.SideId.PLAYER)


## A fresh Battle: reloading the scene rebuilds the Battle and every view from scratch.
func _on_play_again_pressed() -> void:
	get_tree().reload_current_scene()


func _on_drag_started(card: Card) -> void:
	var hand_index: int = hand_views.find(card)
	if hand_index == -1 or not battle.can_play(hand_index):
		return
	for target: BattleTarget in battle.valid_targets(hand_index):
		_highlight_target(target)


## Plays the dropped Card if Battle allows it; otherwise it springs back to the Hand.
func _on_card_dropped(card: Card, hero_view: HeroView, card_slot: CardSlot) -> void:
	_clear_highlights()
	var hand_index: int = hand_views.find(card)
	var played: bool = false
	if hand_index != -1:
		if card.card_data.needs_target():
			var target: BattleTarget = _target_under(hero_view, card_slot)
			if target != null:
				played = battle.play_card(hand_index, target)
		elif card.position.y < BOARD_BOTTOM_Y:
			played = battle.play_card(hand_index)
	if not played:
		player_hand.animate_card_to_position(card, card.position_in_hand)


## Pressing on a Board Minion: only the player's ready Minions can aim an Attack.
func _on_attack_started(attacker: Card) -> void:
	var slot: int = board_views[Battle.SideId.PLAYER].find(attacker)
	if slot == -1 or not battle.can_attack(Battle.SideId.PLAYER, slot):
		card_manager.cancel_attack()
		return
	for target: BattleTarget in battle.attack_targets(Battle.SideId.PLAYER, slot):
		_highlight_target(target)


func _on_attack_dropped(attacker: Card, hero_view: HeroView, card_slot: CardSlot) -> void:
	_clear_highlights()
	var slot: int = board_views[Battle.SideId.PLAYER].find(attacker)
	var target: BattleTarget = _target_under(hero_view, card_slot)
	if slot != -1 and target != null:
		battle.attack(Battle.SideId.PLAYER, slot, target)


## What a drop over these views is aimed at, or null.
func _target_under(hero_view: HeroView, card_slot: CardSlot) -> BattleTarget:
	if hero_view != null:
		return BattleTarget.hero(hero_view.side)
	if card_slot != null:
		return BattleTarget.slot(card_slot.side, card_slot.index)
	return null


func _highlight_target(target: BattleTarget) -> void:
	if target.is_hero():
		hero_views[target.side].set_highlighted(true)
	else:
		slot_views[target.side][target.slot_index].set_highlighted(true)


func _clear_highlights() -> void:
	for hero_view: HeroView in hero_views:
		hero_view.set_highlighted(false)
	for row: Array in slot_views:
		for card_slot: CardSlot in row:
			card_slot.set_highlighted(false)


func _on_turn_started(side: Battle.SideId) -> void:
	var is_player: bool = side == Battle.SideId.PLAYER
	# Minions become ready at the end of the start of Turn, after this signal
	_update_board.call_deferred()
	turn_banner.text = "Your Turn" if is_player else "Enemy Turn"
	end_turn_button.disabled = not is_player
	if not is_player:
		_play_enemy_turn()


## The Enemy takes no actions yet: it draws (in Battle), waits a moment and ends its Turn.
func _play_enemy_turn() -> void:
	await get_tree().create_timer(ENEMY_TURN_DELAY).timeout
	battle.end_turn()


func _on_card_drawn(side: Battle.SideId, card_data: CardData) -> void:
	if side != Battle.SideId.PLAYER:
		return
	var card: Card = card_scene.instantiate()
	card.card_data = card_data
	card.position = deck.position
	card_manager.add_child(card)
	hand_views.append(card)
	player_hand.add_card_to_hand(card)
	card.card_flip()
	_update_counts()
	_update_playable()


func _on_card_discarded(side: Battle.SideId, _card_data: CardData) -> void:
	if side != Battle.SideId.PLAYER:
		return
	# Battle always discards from the front of the Hand
	_discard_view(hand_views.pop_front())


func _on_card_played(side: Battle.SideId, hand_index: int, card_data: CardData, target: BattleTarget) -> void:
	if side != Battle.SideId.PLAYER:
		return
	var card: Card = hand_views.pop_at(hand_index)
	if card_data is MinionData:
		_place_view(card, target)
	else:
		_discard_view(card)


## Moves a played Minion's Card view from the Hand into its Card Slot, at Board size.
func _place_view(card: Card, target: BattleTarget) -> void:
	player_hand.remove_card_from_hand(card)
	player_hand.update_hand_positions()
	_put_on_board(card, target.side, target.slot_index)
	_update_playable()
	_update_board()


## Makes a Card view the Board view of the Minion in side's slot, and moves it there at Board size.
func _put_on_board(card: Card, side: Battle.SideId, slot: int) -> void:
	card.on_board = true
	card.z_index = 0
	board_views[side][slot] = card
	(card.body as Minion).track(battle, side, slot)
	var card_slot: CardSlot = slot_views[side][slot]
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(card, "position", card_slot.position, 0.15)
	tween.tween_property(card, "scale", Vector2.ONE * BOARD_SCALE, 0.15)


## The player's Minions get their view from the Hand (see _place_view); the Enemy's are made here.
func _on_minion_placed(side: Battle.SideId, slot: int, minion: MinionState) -> void:
	if side != Battle.SideId.ENEMY:
		return
	var card: Card = card_scene.instantiate()
	card.card_data = minion.card
	card.position = slot_views[side][slot].position
	card_manager.add_child(card)
	card.card_flip()
	_put_on_board(card, side, slot)


## The attacker lunges a little way toward its target and back.
func _on_minion_attacked(side: Battle.SideId, slot: int, target: BattleTarget) -> void:
	var card: Card = board_views[side][slot]
	var target_position: Vector2 = _target_position(target)
	var home: Vector2 = card.position
	var tween: Tween = create_tween()
	tween.tween_property(card, "position", home.lerp(target_position, 0.3), 0.1)
	tween.tween_property(card, "position", home, 0.15)
	_update_board()


func _on_minion_defeated(side: Battle.SideId, slot: int, _card_data: MinionData) -> void:
	var card: Card = board_views[side][slot]
	board_views[side][slot] = null
	card.collision_shape.set_deferred("disabled", true)
	var tween: Tween = create_tween()
	tween.tween_property(card, "modulate:a", 0.0, 0.4)
	tween.tween_callback(card.queue_free)
	_update_counts()


## Pops a damage number off whatever was hit.
func _on_damage_taken(target: BattleTarget, amount: int, _blocked: int) -> void:
	var label := Label.new()
	label.text = "-%d" % amount
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", DAMAGE_COLOR)
	label.z_index = 100
	label.position = _target_position(target) + Vector2(-20, -40)
	add_child(label)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - 50, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)
	tween.chain().tween_callback(label.queue_free)


func _target_position(target: BattleTarget) -> Vector2:
	if target.is_hero():
		return hero_views[target.side].position
	return slot_views[target.side][target.slot_index].position


## Glows the player's Minions that can attack and dims the rest.
func _update_board() -> void:
	for slot in Battle.BOARD_SIZE:
		var card: Card = board_views[Battle.SideId.PLAYER][slot]
		if card != null:
			card.modulate = READY_TINT if battle.can_attack(Battle.SideId.PLAYER, slot) else NOT_READY_TINT


## Moves a Card view out of the Hand to the Discard Pile and frees it.
func _discard_view(card: Card) -> void:
	player_hand.remove_card_from_hand(card)
	player_hand.update_hand_positions()
	card.collision_shape.disabled = true
	var tween: Tween = create_tween()
	tween.tween_property(card, "position", discard_pile_label.position, 0.2)
	tween.tween_callback(card.queue_free)
	_update_counts()
	_update_playable()


func _on_deck_reshuffled(side: Battle.SideId) -> void:
	if side == Battle.SideId.PLAYER:
		_update_counts()


func _on_energy_changed(side: Battle.SideId, energy: int) -> void:
	if side == Battle.SideId.PLAYER:
		energy_label.text = "%d/%d" % [energy, Battle.ENERGY_PER_TURN]
		_update_playable()


## Greys out the Hand Cards the player can't play right now.
func _update_playable() -> void:
	for i in hand_views.size():
		hand_views[i].modulate = Color.WHITE if battle.can_play(i) else UNPLAYABLE_TINT


func _update_counts() -> void:
	deck.set_count(battle.deck_count(Battle.SideId.PLAYER))
	discard_pile_label.text = "Discard Pile: %d" % battle.discard_count(Battle.SideId.PLAYER)
