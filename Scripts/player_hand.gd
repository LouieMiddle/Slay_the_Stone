class_name PlayerHand
extends Node2D

const CARD_WIDTH = 100
const HAND_Y_POSITION = 500

var player_hand: Array[Card] = []
var center_screen: Vector2


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_screen = get_viewport_rect().size


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func add_card_to_hand(card: Card) -> void:
	player_hand.insert(0, card)
	card.name = "Card_%s" % [str(player_hand.size())]
	update_hand_positions()


func remove_card_from_hand(card: Card) -> void:
	if card in player_hand:
		player_hand.erase(card)


func update_hand_positions() -> void:
	for i in range(player_hand.size()):
		var new_position: Vector2 = Vector2(calculate_card_x_position(i), HAND_Y_POSITION)
		var card: Card = player_hand[i]
		card.position_in_hand = new_position
		animate_card_to_position(card, new_position)


func calculate_card_x_position(index: int) -> int:
	var x_offset: int = (player_hand.size() - 1) * CARD_WIDTH
	var x_position: int = (center_screen.x / 2) + (index * CARD_WIDTH) - (x_offset / 2)
	return x_position


# TODO: Optional animate speed
func animate_card_to_position(card: Card, position: Vector2) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", position, 0.1)
