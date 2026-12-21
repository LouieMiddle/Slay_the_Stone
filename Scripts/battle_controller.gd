class_name BattleController
extends Node2D
## Owns the Battle, turns input into its commands and updates the views from its signals (ADR 0003).

## Pause on the Enemy's Turn so the player can see it happen.
const ENEMY_TURN_DELAY: float = 0.6
const card_scene: PackedScene = preload("res://Scenes/Card.tscn")

@export var player_deck_list: DeckList = preload("res://Cards/player_starting_deck.tres")
@export var enemy_deck_list: DeckList = preload("res://Cards/enemy_starting_deck.tres")

var battle: Battle
## The player's Hand Card views, in the same order as the Battle's Hand.
var hand_views: Array[Card] = []

@onready var card_manager: CardManager = $CardManager
@onready var player_hand: PlayerHand = $PlayerHand
@onready var deck: Deck = $Deck
@onready var discard_pile_label: Label = $DiscardPileLabel
@onready var energy_label: Label = $EnergyLabel
@onready var turn_banner: Label = $TurnBanner
@onready var end_turn_button: Button = $EndTurnButton


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	battle = Battle.new(player_deck_list, enemy_deck_list, rng)
	battle.turn_started.connect(_on_turn_started)
	battle.card_drawn.connect(_on_card_drawn)
	battle.card_discarded.connect(_on_card_discarded)
	battle.deck_reshuffled.connect(_on_deck_reshuffled)
	battle.energy_changed.connect(_on_energy_changed)
	end_turn_button.pressed.connect(_on_end_turn_button_pressed)
	_update_counts()
	battle.start()


func _on_end_turn_button_pressed() -> void:
	battle.end_turn()


func _on_turn_started(side: Battle.SideId) -> void:
	var is_player: bool = side == Battle.SideId.PLAYER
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


func _on_card_discarded(side: Battle.SideId, _card_data: CardData) -> void:
	if side != Battle.SideId.PLAYER:
		return
	# Battle always discards from the front of the Hand
	var card: Card = hand_views.pop_front()
	# Until Minions are placed through Battle (ticket 05), a Card dropped in a Card Slot is still
	# in the Hand, so it is discarded too and its slot must be freed.
	if card.card_slot != null:
		card.card_slot.card_in_slot = false
	player_hand.remove_card_from_hand(card)
	player_hand.update_hand_positions()
	var tween: Tween = create_tween()
	tween.tween_property(card, "position", discard_pile_label.position, 0.2)
	tween.tween_callback(card.queue_free)
	_update_counts()


func _on_deck_reshuffled(side: Battle.SideId) -> void:
	if side == Battle.SideId.PLAYER:
		_update_counts()


func _on_energy_changed(side: Battle.SideId, energy: int) -> void:
	if side == Battle.SideId.PLAYER:
		energy_label.text = "%d/%d" % [energy, Battle.ENERGY_PER_TURN]


func _update_counts() -> void:
	deck.set_count(battle.deck_count(Battle.SideId.PLAYER))
	discard_pile_label.text = "Discard Pile: %d" % battle.discard_count(Battle.SideId.PLAYER)
